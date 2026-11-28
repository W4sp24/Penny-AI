import 'package:equatable/equatable.dart';

/// Money as integer minor units (centavos, cents) plus a currency code.
/// No screen should ever do math on a double.
class Money extends Equatable {
  const Money(this.amountMinor, this.currency);

  final int amountMinor; // e.g. 18050 = 180.50
  final String currency; // ISO 4217, e.g. "PHP"

  // TODO: formatting (intl), parsing, add/subtract, fx conversion (FR-08).

  @override
  List<Object?> get props => [amountMinor, currency];
}
