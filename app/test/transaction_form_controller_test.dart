import 'package:app/core/money/money.dart';
import 'package:app/data/models/scan_result.dart';
import 'package:app/data/models/transaction.dart';
import 'package:app/features/transactions/widgets/transaction_form_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final receiptDate = DateTime(2026, 1, 5);

  TransactionFormController scanned() => TransactionFormController()
    ..source = TransactionSource.scan
    ..applyResult(
      ScanResult(
        merchant: 'Jollibee',
        total: const Money(48600, 'PHP'),
        date: receiptDate,
        categoryId: 'food',
        confidence: 0.9,
      ),
    );

  test('a correction changes only what was mentioned', () {
    final form = scanned();
    form.applyCorrection(
      ScanResult(
        total: const Money(50000, 'PHP'),
        date: DateTime.now(), // the backend's answer when no date was said
        confidence: 0.9,
      ),
    );
    expect(form.amountMinor, 50000);
    expect(form.merchant.text, 'Jollibee');
    expect(form.categoryId, 'food');
    expect(form.date, receiptDate);
    expect(form.source, TransactionSource.scan);
  });

  test('a correction can move the date', () {
    final form = scanned();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    form.applyCorrection(ScanResult(date: yesterday));
    expect(DateUtils.isSameDay(form.date, yesterday), isTrue);
  });

  test('quick add marks the source and remembers the suggestion', () {
    final form = TransactionFormController();
    form.applyQuickAdd(const ScanResult(categoryId: 'food'));
    expect(form.source, TransactionSource.quickAdd);
    expect(form.suggestedCategoryId, 'food');
    expect(form.fills, 1);
  });
}
