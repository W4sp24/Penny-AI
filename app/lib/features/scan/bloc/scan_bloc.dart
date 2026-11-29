import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../data/models/category.dart';
import '../../../data/models/scan_result.dart';
import '../../../data/repositories/ai_repository.dart';
import '../../../data/repositories/transaction_repository.dart';

part 'scan_event.dart';
part 'scan_state.dart';

/// Runs the receipt scan: get a transaction id, upload the photo, then ask
/// Penny to read it. Nothing is saved here; Review saves after the person
/// checks the fields.
class ScanBloc extends Bloc<ScanEvent, ScanState> {
  ScanBloc({
    required AiRepository aiRepository,
    required TransactionRepository transactionRepository,
    required this.baseCurrency,
  })  : _ai = aiRepository,
        _transactions = transactionRepository,
        super(const ScanInitial()) {
    on<ScanStarted>(_onStarted);
  }

  final AiRepository _ai;
  final TransactionRepository _transactions;
  final String baseCurrency;

  Future<void> _onStarted(ScanStarted event, Emitter<ScanState> emit) async {
    emit(const ScanInProgress());

    String? txnId;
    String? receiptPath;
    try {
      // The photo is stored as receipts/{uid}/{txnId}.jpg, so the id comes
      // first.
      txnId = _transactions.newId();
      receiptPath = await _ai.uploadReceipt(event.photo, txnId);
      final result = await _ai.scanReceipt(
        receiptPath,
        baseCurrency: baseCurrency,
        categories: event.categories,
      );
      emit(ScanSuccess(txnId: txnId, receiptPath: receiptPath, result: result));
    } on Failure catch (e) {
      emit(ScanFailure(e.message, txnId: txnId, receiptPath: receiptPath));
    }
  }
}
