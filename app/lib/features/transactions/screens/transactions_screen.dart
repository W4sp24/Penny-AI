import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/transaction.dart';
import '../../../data/repositories/ai_repository.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../categories/categories_cubit.dart';
import '../../quick_add/bloc/quick_add_bloc.dart';
import '../../quick_add/widgets/quick_add_bar.dart';
import '../../shared-screen-components/shared_components.dart';
import '../bloc/transactions_bloc.dart';
import '../widgets/receipt_row.dart';
import '../widgets/transaction_fields.dart';
import '../widgets/transaction_form_controller.dart';

/// Screen 4: add a new transaction, or edit one when [existing] is given.
/// In add mode the "Tell Penny" quick-add bar sits on top.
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
    context.read<TransactionBloc>().add(TransactionSaveRequested(
          type: _form.type,
          amountText: _form.amount.text,
          categoryId: _form.categoryId,
          merchant: _form.merchant.text,
          note: _form.note.text,
          date: _form.date,
          original: widget.existing,
          source: _form.source,
        ));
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
      messenger.showSnackBar(SnackBar(
        content: Text(state.isNew ? 'Transaction added' : 'Changes saved'),
      ));
      _close();
    } else if (state is TransactionDeleted) {
      messenger.showSnackBar(const SnackBar(content: Text('Transaction deleted')));
      _close();
    } else if (state is TransactionFailure) {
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
                          QuickAddBar(onResult: _form.applyQuickAdd),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                        TransactionFields(
                          controller: _form,
                          categories: categories,
                        ),
                        if (widget.existing?.receiptPath != null) ...[
                          const SizedBox(height: AppSpacing.xl),
                          const ReceiptRow(),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        if (_isEdit)
                          PennyButton(
                            label: 'Delete transaction',
                            icon: Icons.delete_outline_rounded,
                            variant: PennyButtonVariant.destructive,
                            onPressed: saving ? null : _confirmDelete,
                          )
                        else
                          PennyButton(
                            label: 'Have a receipt? Scan it instead',
                            icon: Icons.document_scanner_outlined,
                            variant: PennyButtonVariant.text,
                            onPressed: () => context.pushReplacement('/scan'),
                          ),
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
