import 'package:app/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Money compares by value', () {
    expect(const Money(18050, 'PHP'), const Money(18050, 'PHP'));
  });

  // TODO: formatting and conversion tests once Money has them.
}
