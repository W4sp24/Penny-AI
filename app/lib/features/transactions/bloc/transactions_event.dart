part of 'transactions_bloc.dart';

sealed class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

/// Save the form (FR-06 add, FR-07 edit). The values come straight from the
/// form fields; the bloc checks them and builds the Transaction.
final class TransactionSaveRequested extends TransactionEvent {
  const TransactionSaveRequested({
    required this.type,
    required this.amountText,
    required this.categoryId,
    required this.merchant,
    required this.note,
    required this.date,
    this.original,
    this.id,
    this.source = TransactionSource.manual,
    this.receiptPath,
  });

  final TransactionType type;
  final String amountText; // what the person typed, e.g. "180.50"
  final String? categoryId;
  final String merchant;
  final String note;
  final DateTime date;

  /// The transaction being edited, or null when adding a new one.
  final Transaction? original;

  /// Id to use for a new transaction. Scan passes the id it already used
  /// for the receipt photo; leave null to get a fresh one.
  final String? id;
  final TransactionSource source;
  final String? receiptPath;

  @override
  List<Object?> get props => [
        type, amountText, categoryId, merchant, note, date,
        original, id, source, receiptPath,
      ];
}

/// Delete a transaction (FR-08), after the person confirmed.
final class TransactionDeleteRequested extends TransactionEvent {
  const TransactionDeleteRequested(this.transaction);

  final Transaction transaction;

  @override
  List<Object?> get props => [transaction];
}
