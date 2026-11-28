import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';
import 'transaction.dart';

/// What the backend returns for a receipt scan (`scan_receipt`) or a quick-add
/// sentence (`parse_quick_add`). It is only a suggestion: nothing is saved
/// until the user confirms the pre-filled form.
class ScanResult extends Equatable {
  const ScanResult({
    this.merchant,
    this.total,
    this.date,
    this.categoryId,
    this.type,
    this.confidence = 0,
  });

  /// Below this the app treats the result as a failed read (FR-14).
  static const lowConfidenceThreshold = 0.6;

  final String? merchant;
  final Money? total;
  final DateTime? date;
  final String? categoryId;
  final TransactionType? type; // quick add only
  final double confidence;

  /// True when the app should fall back to the manual form.
  bool get isLowConfidence =>
      total == null || confidence < lowConfidenceThreshold;

  /// Builds a result from the backend JSON.
  /// A scan sends `totalMinor`, quick add sends `amountMinor`; both are accepted.
  factory ScanResult.fromMap(Map<String, dynamic> map) {
    // Pick whichever amount key the backend sent.
    num? minor = map['totalMinor'];
    minor ??= map['amountMinor'];

    // Only build a Money when both the amount and the currency are present.
    Money? total;
    final currency = map['currency'] as String?;
    if (minor != null && currency != null) {
      total = Money(minor.toInt(), currency);
    }

    // The date arrives as text like "2026-11-29"; it may be missing.
    DateTime? date;
    final dateText = map['date'] as String?;
    if (dateText != null) {
      date = DateTime.tryParse(dateText);
    }

    return ScanResult(
      merchant: map['merchant'] as String?,
      total: total,
      date: date,
      categoryId: map['suggestedCategoryId'] as String?,
      type: _typeFrom(map['type'] as String?),
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0,
    );
  }

  static TransactionType? _typeFrom(String? value) {
    if (value == 'expense') return TransactionType.expense;
    if (value == 'income') return TransactionType.income;
    return null;
  }

  @override
  List<Object?> get props =>
      [merchant, total, date, categoryId, type, confidence];
}
