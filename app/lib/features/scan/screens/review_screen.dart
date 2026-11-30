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
import '../../shared-screen-components/shared_components.dart';
import '../../transactions/bloc/transactions_bloc.dart';
import '../../transactions/widgets/transaction_fields.dart';
import '../../transactions/widgets/transaction_form_controller.dart';
import '../bloc/scan_bloc.dart';
import '../receipt_capture.dart';
import '../widgets/reading_overlay.dart';
import '../widgets/receipt_preview.dart';

/// Screen 6: Review. Shows the receipt photo, then the fields Penny filled
/// in, so the person can check them before saving (FR-12, FR-13, FR-17).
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
    return MultiBlocListener(
      listeners: [
        BlocListener<ScanBloc, ScanState>(
          // Fill the form once, when Penny's answer arrives.
          listener: (context, state) {
            if (state is ScanSuccess) _form.applyResult(state.result);
          },
        ),
        BlocListener<TransactionBloc, TransactionState>(listener: _onSaveState),
      ],
      child: BlocBuilder<ScanBloc, ScanState>(
        builder: (context, scan) {
          return Scaffold(
            backgroundColor: AppColors.cameraPanel,
            body: Stack(
              children: [
                Column(
                  children: [
                    ReceiptPreview(photo: widget.photo),
                    Expanded(child: _sheet(context, scan, categories)),
                  ],
                ),
                if (scan is ScanInProgress || scan is ScanInitial)
                  const Positioned.fill(child: ReadingOverlay()),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The grouped panel that slides over the bottom of the photo.
  Widget _sheet(
      BuildContext context, ScanState scan, CategoriesCubit categories) {
    final suggested = scan is ScanSuccess
        ? categories.byId(scan.result.categoryId)
        : null;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: ListenableBuilder(
        listenable: _form,
        builder: (context, _) {
          final saving =
              context.watch<TransactionBloc>().state is TransactionSaving;
          return Column(
            children: [
              _SheetHeader(
                  onRetake: () => captureReceipt(context, replace: true)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    _status(scan),
                    const SizedBox(height: AppSpacing.lg),
                    TransactionFields(
                      controller: _form,
                      categories: categories.state,
                      amountLabel: 'Total',
                      categoryHint: _categoryHint(suggested?.id, suggested?.name),
                    ),
                  ],
                ),
              ),
              _SaveBar(
                label: _saveLabel(categories),
                loading: saving,
                onSave: _form.isComplete ? () => _save(scan) : null,
              ),
            ],
          );
        },
      ),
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

  /// What Penny managed to read, as a banner above the fields.
  Widget _status(ScanState scan) {
    if (scan is ScanFailure) {
      return PennyBanner(
        tone: BannerTone.error,
        title: "Penny couldn't read this one",
        body: '${scan.message} You can still type the details in below.',
      );
    }
    if (scan is ScanSuccess && scan.result.isLowConfidence) {
      return const PennyBanner(
        tone: BannerTone.warning,
        title: "Penny wasn't sure about this one",
        body: 'Check the total, store and date before saving.',
      );
    }
    return const PennyBanner(
      tone: BannerTone.penny,
      title: 'Penny read your receipt',
      body: 'Check the details, then save.',
    );
  }
}

/// The drag handle and "Retake · Check receipt" row (v4 "Sheet" header).
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.onRetake});

  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 5),
        Container(
          width: 36,
          height: 5,
          decoration: BoxDecoration(
            color: const Color(0xFFC4CBD5),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: onRetake,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.link,
                      textStyle: AppText.body,
                    ),
                    child: const Text('Retake'),
                  ),
                ),
              ),
              Text('Check receipt', style: AppText.headline),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ],
    );
  }
}

/// The frosted bar at the bottom with the one primary button.
class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.label,
    required this.loading,
    required this.onSave,
  });

  final String label;
  final bool loading;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: Color(0xD1F4FBF7),
        border: Border(top: BorderSide(color: AppColors.separator)),
      ),
      child: PennyButton(
        label: label,
        loading: loading,
        loadingLabel: 'Saving…',
        onPressed: onSave,
      ),
    );
  }
}
