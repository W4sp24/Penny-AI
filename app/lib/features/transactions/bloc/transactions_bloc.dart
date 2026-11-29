import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/errors/failure.dart';
import '../../../core/money/money.dart';
import '../../../data/models/transaction.dart';
import '../../../data/repositories/transaction_repository.dart';

part 'transactions_event.dart';
part 'transactions_state.dart';

/// Adds, edits and deletes transactions (FR-06 to FR-08).
/// Used by the Transaction form and by Review (after a scan).
class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  TransactionBloc({
    required TransactionRepository transactionRepository,
    required this.baseCurrency,
  })  : _repository = transactionRepository,
        super(const TransactionInitial()) {
    on<TransactionSaveRequested>(_onSave);
    on<TransactionDeleteRequested>(_onDelete);
  }

  final TransactionRepository _repository;
  final String baseCurrency;

  Future<void> _onSave(
    TransactionSaveRequested event,
    Emitter<TransactionState> emit,
  ) async {
    // 1. Check the amount.
    final Money amount;
    try {
      amount = Money.fromDecimal(event.amountText, baseCurrency);
    } on FormatException {
      emit(const TransactionFailure('Enter an amount like 180 or 180.50.'));
      return;
    }
    if (amount.minor <= 0) {
      emit(const TransactionFailure('The amount must be more than zero.'));
      return;
    }

    // 2. Check the category.
    final categoryId = event.categoryId;
    if (categoryId == null) {
      emit(const TransactionFailure('Pick a category.'));
      return;
    }

    emit(const TransactionSaving());
    try {
      final original = event.original;
      final txn = Transaction(
        id: original?.id ?? event.id ?? _repository.newId(),
        type: event.type,
        amount: amount,
        // PHP only for now, so the base amount equals the amount.
        baseAmount: amount,
        fxRate: 1,
        fxDate: DateFormat('yyyy-MM-dd').format(event.date),
        categoryId: categoryId,
        merchant: event.merchant.trim(),
        note: event.note.trim(),
        date: event.date,
        source: original?.source ?? event.source,
        receiptPath: original?.receiptPath ?? event.receiptPath,
      );

      if (original == null) {
        await _repository.add(txn);
      } else {
        await _repository.update(txn);
      }
      emit(TransactionSaved(txn, isNew: original == null));
    } on Failure catch (e) {
      emit(TransactionFailure(e.message));
    }
  }

  Future<void> _onDelete(
    TransactionDeleteRequested event,
    Emitter<TransactionState> emit,
  ) async {
    emit(const TransactionSaving());
    try {
      await _repository.delete(event.transaction);
      emit(TransactionDeleted(event.transaction));
    } on Failure catch (e) {
      emit(TransactionFailure(e.message));
    }
  }
}
