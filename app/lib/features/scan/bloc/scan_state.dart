part of 'scan_bloc.dart';

sealed class ScanState extends Equatable {
  const ScanState();

  @override
  List<Object?> get props => [];
}

final class ScanInitial extends ScanState {
  const ScanInitial();
}

/// Uploading the photo and waiting for Penny ("Penny is reading your
/// receipt…").
final class ScanInProgress extends ScanState {
  const ScanInProgress();
}

/// Penny answered. [txnId] and [receiptPath] are used when saving, so the
/// photo stays linked to the transaction.
final class ScanSuccess extends ScanState {
  const ScanSuccess({
    required this.txnId,
    required this.receiptPath,
    required this.result,
  });

  final String txnId;
  final String receiptPath;
  final ScanResult result;

  @override
  List<Object?> get props => [txnId, receiptPath, result];
}

/// The upload or the read failed. The person can still type the details
/// in by hand (FR-14). [receiptPath] is set if the photo did upload.
final class ScanFailure extends ScanState {
  const ScanFailure(this.message, {this.txnId, this.receiptPath});

  final String message;
  final String? txnId;
  final String? receiptPath;

  @override
  List<Object?> get props => [message, txnId, receiptPath];
}
