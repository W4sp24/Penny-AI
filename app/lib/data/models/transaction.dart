import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

enum TransactionType { expense, income }

enum TransactionSource { manual, scan, quickAdd }

/// users/{uid}/transactions/{txnId}
class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.baseAmount,
    this.fxRate = 1,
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
  final Money amount; // in the currency the user paid in
  final Money baseAmount; // converted to the user's base currency
  final double fxRate;
  final String fxDate; // "yyyy-MM-dd" of the rate used
  final String categoryId;
  final String merchant;
  final String note;
  final DateTime date;
  final TransactionSource source;
  final String? receiptPath; // Storage path receipts/{uid}/{txnId}.jpg

  /// Builds a Transaction from a Firestore document.
  /// [baseCurrency] comes from the user's profile: the document stores only
  /// `baseAmountMinor`, not the base currency itself.
  factory Transaction.fromMap(
    Map<String, dynamic> map,
    String id, {
    required String baseCurrency,
  }) {
    // Firestore stores two plain fields; we rebuild one Money from them.
    final amount = Money(map['amountMinor'] as int, map['currency'] as String);
    final baseAmount = Money(map['baseAmountMinor'] as int, baseCurrency);

    // Firestore stores dates as a Timestamp, so convert it back to a DateTime.
    final timestamp = map['date'] as Timestamp;

    // Optional text fields may be missing, so fall back to an empty string.
    final merchant = map['merchant'] ?? '';
    final note = map['note'] ?? '';

    return Transaction(
      id: id,
      type: TransactionType.values.byName(map['type'] as String),
      amount: amount,
      baseAmount: baseAmount,
      fxRate: (map['fxRate'] as num).toDouble(),
      fxDate: map['fxDate'] as String,
      categoryId: map['categoryId'] as String,
      merchant: merchant,
      note: note,
      date: timestamp.toDate(),
      source: _sourceFromString(map['source'] as String?),
      receiptPath: map['receiptPath'] as String?,
    );
  }

  /// Turns the Transaction into a Firestore document.
  /// The id is the document id, so it is not part of the map.
  Map<String, dynamic> toMap() => {
        'type': type.name,
        'amountMinor': amount.minor,
        'currency': amount.currency,
        'baseAmountMinor': baseAmount.minor,
        'fxRate': fxRate,
        'fxDate': fxDate,
        'categoryId': categoryId,
        'merchant': merchant,
        'note': note,
        'date': Timestamp.fromDate(date),
        'source': _sourceToString(source),
        'receiptPath': receiptPath,
      };

  // The ERD stores the source as "manual", "scan" or "quick_add".
  static TransactionSource _sourceFromString(String? value) {
    if (value == 'scan') return TransactionSource.scan;
    if (value == 'quick_add') return TransactionSource.quickAdd;
    return TransactionSource.manual;
  }

  static String _sourceToString(TransactionSource source) {
    if (source == TransactionSource.scan) return 'scan';
    if (source == TransactionSource.quickAdd) return 'quick_add';
    return 'manual';
  }

  // Equatable compares these fields, so two Transactions with the same
  // values are equal. Add any new field here too.
  @override
  List<Object?> get props => [
        id, type, amount, baseAmount, fxRate, fxDate, categoryId,
        merchant, note, date, source, receiptPath,
      ];
}
