import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';
import 'transaction.dart';

/// What the backend returns for a receipt scan (`scan_receipt`) or a quick-add

class ScanResult extends Equatable {
  const ScanResult({
    this.merchant,
    this.total,
    this.date,
    this.categoryId,
    this.type,
    this.confidence = 0,
  });

  /// Below this the app treats the result as a failed read 
  static const lowConfidenceThreshold = 0.6;

  final String? merchant;
  final Money? total;
  final DateTime? date;
  final String? categoryId;
  final TransactionType? type; 
  final double confidence;

  
  bool get isLowConfidence =>
      total == null || confidence < lowConfidenceThreshold;

  /// Builds a result from the backend JSON.
  /// A scan sends `totalMinor`, quick add sends `amountMinor`; both are accepted.
  factory ScanResult.fromMap(Map<String, dynamic> map) {
    final minor = (map['totalMinor'] ?? map['amountMinor']) as num?;
    final currency = map['currency'] as String?;

    return ScanResult(
      merchant: map['merchant'] as String?,
      total: (minor != null && currency != null)
          ? Money(minor.toInt(), currency)
          : null,
      date: DateTime.tryParse((map['date'] as String?) ?? ''),
      categoryId: map['suggestedCategoryId'] as String?,
      type: _typeFrom(map['type'] as String?),
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0,
    );
  }

  static TransactionType? _typeFrom(String? value) => switch (value) {
        'expense' => TransactionType.expense,
        'income' => TransactionType.income,
        _ => null,
      };

  @override
  List<Object?> get props =>
      [merchant, total, date, categoryId, type, confidence];
}
