import 'package:app/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Money compares by value', () {
    expect(const Money(18050, 'PHP'), const Money(18050, 'PHP'));
  });

  test('toString formats with symbol and two decimals', () {
    expect(const Money(48600, 'PHP').toString(), '₱486.00');
    expect(const Money(123456789, 'PHP').toString(), '₱1,234,567.89');
  });

  test('fromDecimal converts typed text to minor units', () {
    expect(Money.fromDecimal('180.50', 'PHP').minor, 18050);
    expect(Money.fromDecimal('1,250', 'PHP').minor, 125000);
  });

  test('toBase converts using the rate', () {
    expect(const Money(1000, 'USD').toBase(56, 'PHP'), const Money(56000, 'PHP'));
  });
}
