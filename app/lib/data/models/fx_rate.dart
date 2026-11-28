import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

/// fxRates/{yyyy-MM-dd}, shared and read-only for users.
class FxRate extends Equatable {
  const FxRate({required this.date, required this.base, required this.rates});

  final String date; // yyyy-MM-dd, also the document id
  final String base; // "USD"
  final Map<String, double> rates; // units of each currency per 1 [base]

  factory FxRate.fromMap(Map<String, dynamic> map, String date) {
    final raw = (map['rates'] as Map<String, dynamic>?) ?? const {};
    return FxRate(
      date: date,
      base: map['base'] as String,
      rates: {for (final e in raw.entries) e.key: (e.value as num).toDouble()},
    );
  }

  Map<String, dynamic> toMap() => {'base': base, 'rates': rates};

  /// Converts [amount] to currency [to] through the base currency (FR-08).
  /// Throws an [ArgumentError] if either currency has no rate.
  Money convert(Money amount, String to) {
    final converted = amount.minor / _rateFor(amount.currency) * _rateFor(to);
    return Money(converted.round(), to);
  }

  double _rateFor(String currency) {
    if (currency == base) return 1;
    final rate = rates[currency];
    if (rate == null) throw ArgumentError('No rate for $currency on $date');
    return rate;
  }

  @override
  List<Object?> get props => [date, base, rates];
}
