import 'package:app/data/models/category.dart';
import 'package:app/data/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Category survives toMap then fromMap unchanged', () {
    const category = Category(
      id: 'food',
      name: 'Food',
      icon: 'restaurant',
      color: '#00C27A',
      type: TransactionType.expense,
      isDefault: true,
    );

    expect(Category.fromMap(category.toMap(), 'food'), category);
  });

  test('isDefault falls back to false when the field is missing', () {
    final category = Category.fromMap(
      {'name': 'Gym', 'icon': 'fitness', 'color': '#F79009', 'type': 'expense'},
      'gym',
    );

    expect(category.isDefault, false);
  });
}
