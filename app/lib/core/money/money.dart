import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';


class Money extends Equatable {
  const Money(this.minor, this.currency);

  final int minor; // e.g. 18050 = 180.50
  final String currency; //  "PHP"

  /// Parses what the user types: "180.50" -> Money(18050, 'PHP').
  /// Throws a FormatException if the text is not a number.
  /// 
  
  factory Money.fromDecimal(String text, String currency) {
    final value = double.parse(text.replaceAll(',', ''));
    return Money((value * 100).round(), currency);
  }

  /// Converts to the base currency 
  Money toBase(double rate, String baseCurrency) =>
      Money((minor * rate).round(), baseCurrency);

  /// Display only, e.g. Money(48600, 'PHP') -> "₱486.00".
  @override
  String toString() {
    final symbol = _symbols[currency] ?? '$currency ';
    return '$symbol${NumberFormat('#,##0.00').format(minor / 100)}';
  }

  static const _symbols = {'PHP': '₱', 'USD': '\$', 'EUR': '€', 'JPY': '¥'};

  @override
  List<Object?> get props => [minor, currency];
}
