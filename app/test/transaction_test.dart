import 'package:app/core/money/money.dart';
import 'package:app/data/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Transaction survives toMap then fromMap unchanged', () {
    final txn = Transaction(
      id: 't1',
      type: TransactionType.expense,
      amount: const Money(18000, 'PHP'),
      baseAmount: const Money(18000, 'PHP'),
      fxDate: '2026-11-29',
      categoryId: 'food',
      merchant: 'Jollibee',
      note: 'lunch',
      date: DateTime(2026, 11, 29, 12, 30),
      source: TransactionSource.quickAdd,
    );

    final copy = Transaction.fromMap(txn.toMap(), 't1', baseCurrency: 'PHP');

    expect(copy, txn);
  });

  test('toMap stores money as plain minor-unit fields', () {
    final map = Transaction(
      id: 't1',
      type: TransactionType.income,
      amount: const Money(1500000, 'PHP'),
      baseAmount: const Money(1500000, 'PHP'),
      fxDate: '2026-11-29',
      categoryId: 'salary',
      date: DateTime(2026, 11, 29),
    ).toMap();

    expect(map['amountMinor'], 1500000);
    expect(map['currency'], 'PHP');
    expect(map['source'], 'manual');
  });
}
