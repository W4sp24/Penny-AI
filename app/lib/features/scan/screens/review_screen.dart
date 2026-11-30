import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
import '../../shared-screen-components/shared_components.dart';
import '../../transactions/bloc/transactions_bloc.dart';
import '../../transactions/widgets/transaction_fields.dart';
import '../../transactions/widgets/transaction_form_controller.dart';
import '../bloc/scan_bloc.dart';
import '../receipt_capture.dart';
import '../widgets/reading_overlay.dart';
import '../widgets/receipt_card.dart';

/// Screen 6: the Add sheet after a scan. Shows the receipt, then the fields
/// Penny filled in, so the person can check them before saving (FR-12,
/// FR-13, FR-17).
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.photo});

  final File photo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              CategoriesCubit(context.read<CategoryRepository>()),
        ),
        BlocProvider(
          create: (context) => ScanBloc(
            aiRepository: context.read<AiRepository>(),
            transactionRepository: context.read<TransactionRepository>(),
            baseCurrency: AppConfig.baseCurrency,
          )..add(ScanStarted(photo, context.read<CategoriesCubit>().state)),
        ),
        BlocProvider(
          create: (context) => TransactionBloc(
            transactionRepository: context.read<TransactionRepository>(),
            baseCurrency: AppConfig.baseCurrency,
          ),
        ),
        BlocProvider(
          create: (context) => QuickAddBloc(
            aiRepository: context.read<AiRepository>(),
            baseCurrency: AppConfig.baseCurrency,
          ),
        ),
      ],
      child: _ReviewView(photo: photo),
    );
  }
}

class _ReviewView extends StatefulWidget {
  const _ReviewView({required this.photo});

  final File photo;

  @override
  State<_ReviewView> createState() => _ReviewViewState();
}

class _ReviewViewState extends State<_ReviewView> {
  final _form = TransactionFormController()..source = TransactionSource.scan;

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

  void _save(ScanState scan) {
    String? txnId;
    String? receiptPath;
    if (scan is ScanSuccess) {
      txnId = scan.txnId;
      receiptPath = scan.receiptPath;
    } else if (scan is ScanFailure) {
      txnId = scan.txnId;
      receiptPath = scan.receiptPath;
    }
    context.read<TransactionBloc>().add(TransactionSaveRequested(
          type: _form.type,
          amountText: _form.amount.text,
          categoryId: _form.categoryId,
          merchant: _form.merchant.text,
          note: _form.note.text,
          date: _form.date,
          id: txnId,
          source: TransactionSource.scan,
          receiptPath: receiptPath,
        ));
  }

  void _onSaveState(BuildContext context, TransactionState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state is TransactionSaved) {
      Feels.success();
      messenger.showSnackBar(const SnackBar(content: Text('Receipt saved')));
      context.go('/');
    } else if (state is TransactionFailure) {
      Feels.error();
      messenger.showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  /// "Save ₱486.00 to Food" once the form is complete, otherwise "Save".
  String _saveLabel(CategoriesCubit categories) {
    final category = categories.byId(_form.categoryId);
    final minor = _form.amountMinor;
    if (!_form.isComplete || category == null || minor == null) return 'Save';
    return 'Save ${Money(minor, AppConfig.baseCurrency)} to ${category.name}';
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>();
    final saving = context.watch<TransactionBloc>().state is TransactionSaving;
    return MultiBlocListener(
      listeners: [
        BlocListener<ScanBloc, ScanState>(
          // Fill the form once, when Penny's answer arrives.
          listener: (context, state) {
            if (state is ScanSuccess) {
              Feels.success();
              _form.applyResult(state.result);
            } else if (state is ScanFailure) {
              Feels.error();
            }
          },
        ),
        BlocListener<TransactionBloc, TransactionState>(listener: _onSaveState),
      ],
      child: BlocBuilder<ScanBloc, ScanState>(
        builder: (context, scan) {
          final reading = scan is ScanInProgress || scan is ScanInitial;
          return Scaffold(
            body: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ListenableBuilder(
                    listenable: _form,
                    builder: (context, _) =>
                        _content(context, scan, categories, saving),
                  ),
                  AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.small),
                    child: reading
                        ? ReadingOverlay(photo: widget.photo)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    ScanState scan,
    CategoriesCubit categories,
    bool saving,
  ) {
    final suggested = categories.byId(_form.suggestedCategoryId);
    return Stack(
      children: [
        Column(
          children: [
            SheetHeader(title: 'New transaction', onClose: _close),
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
                children: [
                  ReceiptCard(
                    photo: widget.photo,
                    wasRead: scan is ScanSuccess,
                    onRetake: () => captureReceipt(context, replace: true),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ..._warning(scan),
                  QuickAddBar(
                    correction: true,
                    onResult: _form.applyCorrection,
                  ),
                  const SizedBox(height: 18),
                  TransactionFields(
                    controller: _form,
                    categories: categories.state,
                    amountLabel: 'Total',
                    categoryHint: _categoryHint(suggested?.id, suggested?.name),
                  ),
                ],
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
              onPressed: _form.isComplete ? () => _save(scan) : null,
            ),
          ),
        ),
      ],
    );
  }

  /// The small violet note next to "Category".
  String? _categoryHint(String? suggestedId, String? suggestedName) {
    if (suggestedId == null) return null;
    if (_form.categoryId == null || _form.categoryId == suggestedId) {
      return 'Penny suggests $suggestedName';
    }
    return 'You chose this';
  }

  /// A banner when the read failed or Penny wasn't sure.
  List<Widget> _warning(ScanState scan) {
    final PennyBanner banner;
    if (scan is ScanFailure) {
      banner = PennyBanner(
        tone: BannerTone.error,
        title: "Penny couldn't read this one",
        body: '${scan.message} You can still type the details in below.',
      );
    } else if (scan is ScanSuccess && scan.result.isLowConfidence) {
      banner = const PennyBanner(
        tone: BannerTone.warning,
        title: "Penny wasn't sure about this one",
        body: 'Check the total, store and date before saving.',
      );
    } else {
      return const [];
    }
    return [banner, const SizedBox(height: AppSpacing.md)];
  }
}
