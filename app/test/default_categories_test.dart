import 'package:app/data/default_categories.dart';
import 'package:app/data/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default category ids are unique', () {
    final ids = defaultCategories.map((c) => c.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('has the 8 SRS expense categories and some income ones', () {
    final expenses =
        defaultCategories.where((c) => c.type == TransactionType.expense);
    final income =
        defaultCategories.where((c) => c.type == TransactionType.income);
    expect(expenses.length, 8);
    expect(income, isNotEmpty);
  });

  test('every default is marked isDefault and has a hex color', () {
    for (final c in defaultCategories) {
      expect(c.isDefault, true, reason: c.id);
      expect(c.color, matches(RegExp(r'^#[0-9A-Fa-f]{6}$')), reason: c.id);
    }
  });

  test('the backend fallback category "others" exists', () {
    expect(defaultCategories.any((c) => c.id == 'others'), true);
  });
}
