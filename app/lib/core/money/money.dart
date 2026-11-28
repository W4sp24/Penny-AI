import 'package:equatable/equatable.dart';

/// Money as integer minor units (centavos, cents) plus a currency code.
/// No screen should ever do math on a double.
class Money extends Equatable {
  const Money(this.amountMinor, this.currency);

  final int amountMinor; 
  final String currency; 

 

  @override
  List<Object?> get props => [amountMinor, currency];
}
