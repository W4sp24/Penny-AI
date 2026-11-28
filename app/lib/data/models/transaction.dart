enum TransactionType { expense, income }

enum TransactionSource { manual, scan, quickAdd }

/// users/{uid}/transactions/{txnId}
class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.currency,
    required this.baseAmountMinor,
    required this.fxRate,
    required this.fxDate,
    required this.categoryId,
    this.merchant = '',
    this.note = '',
    required this.date,
    this.source = TransactionSource.manual,
    this.receiptPath,
  });

  final String id;
  final TransactionType type;
  final int amountMinor;
  final String currency;
  final int baseAmountMinor;
  final double fxRate;
  final String fxDate;
  final String categoryId;
  final String merchant;
  final String note;
  final DateTime date;
  final TransactionSource source;
  final String? receiptPath; // Storage path receipts/{uid}/{txnId}.jpg

  // TODO: aiMeta, createdAt / updatedAt, fromFirestore / toFirestore.
}
