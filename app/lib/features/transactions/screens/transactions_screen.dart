import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:image_picker/image_picker.dart';

import '../../../core/config/app_config.dart';
import '../../../core/feedback/feels.dart';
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

/// Screen 4: add a new transaction, or edit one when [existing] is given.
/// In add mode the top offers the three ways to add: scan a receipt with
/// the camera, pick a receipt photo, or tell Penny in a sentence. The form
/// below is for typing it in by hand.
class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key, this.existing});

  final Transaction? existing;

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
      child: _TransactionView(existing: existing),
    );
  }
}

class _TransactionView extends StatefulWidget {
  const _TransactionView({this.existing});

  final Transaction? existing;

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

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>().state;
    return BlocListener<TransactionBloc, TransactionState>(
      listener: _onState,
      child: Scaffold(
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListenableBuilder(
            listenable: _form,
            builder: (context, _) {
              final saving =
                  context.watch<TransactionBloc>().state is TransactionSaving;
              return Column(
                children: [
                  PennyNavBar(
                    title: _isEdit ? 'Edit transaction' : 'New transaction',
                    leadingLabel: 'Cancel',
                    onLeading: _close,
                    actionLabel: _isEdit ? 'Save' : 'Add',
                    onAction: _form.isComplete && !saving ? _save : null,
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 34),
                      children: [
                        if (!_isEdit) ...[
                          const FadeSlideIn(child: _CaptureRow()),
                          const SizedBox(height: AppSpacing.md),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 60),
                            child: QuickAddBar(onResult: _form.applyQuickAdd),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        FadeSlideIn(
                          delay: Duration(milliseconds: _isEdit ? 0 : 120),
                          child: TransactionFields(
                            controller: _form,
                            categories: categories,
                          ),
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
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The two receipt shortcuts at the top of the Add screen. "Scan receipt"
/// opens the camera straight away; "Upload photo" opens the gallery.
/// Either way the photo goes to Review, which replaces this screen.
class _CaptureRow extends StatelessWidget {
  const _CaptureRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CaptureTile(
            icon: Icons.photo_camera_rounded,
            label: 'Scan receipt',
            primary: true,
            onTap: () => captureReceipt(context, replace: true),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _CaptureTile(
            icon: Icons.photo_library_outlined,
            label: 'Upload photo',
            onTap: () => captureReceipt(
              context,
              source: ImageSource.gallery,
              replace: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _CaptureTile extends StatefulWidget {
  const _CaptureTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  State<_CaptureTile> createState() => _CaptureTileState();
}

class _CaptureTileState extends State<_CaptureTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final fg = widget.primary ? Colors.white : AppColors.greenSoftText;
    final radius = BorderRadius.circular(AppRadius.card);
    return AnimatedScale(
      scale: _pressed ? 0.95 : 1,
      duration: Duration(milliseconds: _pressed ? 80 : 320),
      curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: widget.primary ? null : AppColors.greenSoft,
          gradient: widget.primary
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.greenLight, AppColors.greenDark],
                )
              : null,
          boxShadow: widget.primary
              ? const [
                  BoxShadow(
                    color: Color(0x4D00A86B),
                    offset: Offset(0, 6),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onHighlightChanged: (down) => setState(() => _pressed = down),
            child: SizedBox(
              height: 84,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, color: fg, size: 28),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    widget.label,
                    style: AppText.subheadline.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
