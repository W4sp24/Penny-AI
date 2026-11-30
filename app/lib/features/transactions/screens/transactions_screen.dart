import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/app_config.dart';
import '../../../core/feedback/feels.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/transaction.dart';
import '../../../data/repositories/ai_repository.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../categories/categories_cubit.dart';
import '../../quick_add/bloc/quick_add_bloc.dart';
import '../../quick_add/widgets/quick_add_bar.dart';
import '../../scan/receipt_capture.dart';
import '../../shared-screen-components/shared_components.dart';
import '../bloc/transactions_bloc.dart';
import '../widgets/receipt_row.dart';
import '../widgets/transaction_fields.dart';
import '../widgets/transaction_form_controller.dart';

/// Screen 4: the sheet to add a new transaction, or edit one when [existing]
/// is given. In add mode the card on top offers the quick ways: tell Penny
/// in a sentence, scan a receipt, or pick a receipt photo. The form below is
/// for typing it in by hand.
class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key, this.existing, this.tellPenny = false});

  final Transaction? existing;

  /// Opens with the cursor in the "Tell Penny" box.
  final bool tellPenny;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TransactionBloc(
            transactionRepository: context.read<TransactionRepository>(),
            baseCurrency: AppConfig.baseCurrency,
          ),
        ),
        BlocProvider(
          create: (context) =>
              CategoriesCubit(context.read<CategoryRepository>()),
        ),
        BlocProvider(
          create: (context) => QuickAddBloc(
            aiRepository: context.read<AiRepository>(),
            baseCurrency: AppConfig.baseCurrency,
          ),
        ),
      ],
      child: _TransactionView(existing: existing, tellPenny: tellPenny),
    );
  }
}

class _TransactionView extends StatefulWidget {
  const _TransactionView({required this.existing, required this.tellPenny});

  final Transaction? existing;
  final bool tellPenny;

  @override
  State<_TransactionView> createState() => _TransactionViewState();
}

class _TransactionViewState extends State<_TransactionView> {
  late final _form = TransactionFormController(existing: widget.existing);

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _save() {
    context.read<TransactionBloc>().add(
      TransactionSaveRequested(
        type: _form.type,
        amountText: _form.amount.text,
        categoryId: _form.categoryId,
        merchant: _form.merchant.text,
        note: _form.note.text,
        date: _form.date,
        original: widget.existing,
        source: _form.source,
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final txn = widget.existing!;
    final name = txn.merchant.isEmpty ? 'This transaction' : txn.merchant;
    final ok = await showConfirmDialog(
      context,
      title: 'Delete this transaction?',
      message: "$name, ${txn.amount}. This can't be undone.",
      confirmLabel: 'Delete',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (ok && mounted) {
      context.read<TransactionBloc>().add(TransactionDeleteRequested(txn));
    }
  }

  void _onState(BuildContext context, TransactionState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state is TransactionSaved) {
      Feels.success();
      messenger.showSnackBar(
        SnackBar(
          content: Text(state.isNew ? 'Transaction added' : 'Changes saved'),
        ),
      );
      _close();
    } else if (state is TransactionDeleted) {
      Feels.tap();
      messenger.showSnackBar(
        const SnackBar(content: Text('Transaction deleted')),
      );
      _close();
    } else if (state is TransactionFailure) {
      Feels.error();
      messenger.showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  /// "Add ₱180.00 to Food" once the form is complete.
  String _saveLabel(CategoriesCubit categories) {
    if (_isEdit) return 'Save changes';
    final category = categories.byId(_form.categoryId);
    final minor = _form.amountMinor;
    if (!_form.isComplete || category == null || minor == null) {
      return 'Add transaction';
    }
    return 'Add ${Money(minor, AppConfig.baseCurrency)} to ${category.name}';
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>();
    final saving = context.watch<TransactionBloc>().state is TransactionSaving;
    return BlocListener<TransactionBloc, TransactionState>(
      listener: _onState,
      child: Scaffold(
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListenableBuilder(
            listenable: _form,
            builder: (context, _) => Stack(
              children: [
                Column(
                  children: [
                    SheetHeader(
                      title: _isEdit ? 'Edit transaction' : 'New transaction',
                      onClose: _close,
                    ),
                    Expanded(
                      child: ListView(
                        primary: true, // shares the drag with the sheet
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        // Room for the save bar below.
                        padding: EdgeInsets.fromLTRB(
                          16,
                          4,
                          16,
                          110 + MediaQuery.paddingOf(context).bottom,
                        ),
                        children: _fields(categories, saving),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: FrostedBar(
                    child: PennyButton(
                      label: _saveLabel(categories),
                      loading: saving,
                      loadingLabel: 'Saving…',
                      onPressed: _form.isComplete ? _save : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(CategoriesCubit categories, bool saving) {
    return [
      if (!_isEdit) ...[
        QuickAddBar(
          onResult: _form.applyQuickAdd,
          autofocus: widget.tellPenny,
          footer: const _CaptureRow(),
        ),
        const SizedBox(height: 10),
        Text(
          'Penny fills in the details below. You check them, then save.',
          textAlign: TextAlign.center,
          style: AppText.footnote.copyWith(color: AppColors.inkSecondary),
        ),
        const SizedBox(height: 18),
      ],
      TransactionFields(
        controller: _form,
        categories: categories.state,
        categoryHint: _suggestion(categories),
      ),
      if (widget.existing?.receiptPath != null) ...[
        const SizedBox(height: AppSpacing.xl),
        const ReceiptRow(),
      ],
      if (_isEdit) ...[
        const SizedBox(height: AppSpacing.xl),
        PennyButton(
          label: 'Delete transaction',
          icon: Icons.delete_outline_rounded,
          variant: PennyButtonVariant.destructive,
          onPressed: saving ? null : _confirmDelete,
        ),
      ],
    ];
  }

  /// "Penny suggests Food" while Penny's pick is still the one selected.
  String? _suggestion(CategoriesCubit categories) {
    final id = _form.suggestedCategoryId;
    if (id == null || id != _form.categoryId) return null;
    final name = categories.byId(id)?.name;
    return name == null ? null : 'Penny suggests $name';
  }
}

/// The receipt shortcuts inside the Tell Penny card. "Scan" opens the camera
/// straight away; "Photos" opens the gallery. Either way the photo goes to
/// Review, which replaces this sheet.
class _CaptureRow extends StatelessWidget {
  const _CaptureRow();

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(height: 1, thickness: 0.5, color: AppColors.pennyEdge),
    );
    return Column(
      children: [
        Row(
          children: [
            line,
            Container(
              constraints: const BoxConstraints(maxWidth: 220),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'or capture a receipt',
                textAlign: TextAlign.center,
                style: AppText.footnote.copyWith(
                  color: AppColors.pennyText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            line,
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: PennyButton(
                label: 'Scan',
                icon: Icons.document_scanner_outlined,
                onPressed: () => captureReceipt(context, replace: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PennyButton(
                label: 'Photos',
                icon: Icons.photo_outlined,
                variant: PennyButtonVariant.plain,
                onPressed: () => captureReceipt(
                  context,
                  source: ImageSource.gallery,
                  replace: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
