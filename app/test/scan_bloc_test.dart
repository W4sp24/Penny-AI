import 'dart:io';

import 'package:app/core/errors/failure.dart';
import 'package:app/core/money/money.dart';
import 'package:app/data/default_categories.dart';
import 'package:app/data/models/scan_result.dart';
import 'package:app/data/repositories/ai_repository.dart';
import 'package:app/data/repositories/transaction_repository.dart';
import 'package:app/features/scan/bloc/scan_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAiRepository extends Mock implements AiRepository {}

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late MockAiRepository ai;
  late MockTransactionRepository transactions;
  final photo = File('receipt.jpg');
  const path = 'receipts/u1/t1.jpg';

  setUpAll(() => registerFallbackValue(File('x')));

  setUp(() {
    ai = MockAiRepository();
    transactions = MockTransactionRepository();
    when(() => transactions.newId()).thenReturn('t1');
    when(() => ai.uploadReceipt(any(), any())).thenAnswer((_) async => path);
  });

  ScanBloc build() => ScanBloc(
        aiRepository: ai,
        transactionRepository: transactions,
        baseCurrency: 'PHP',
      );

  blocTest<ScanBloc, ScanState>(
    'uploads with a new id, then returns what Penny read',
    setUp: () {
      when(() => ai.scanReceipt(path,
              baseCurrency: 'PHP', categories: any(named: 'categories')))
          .thenAnswer((_) async => const ScanResult(
              merchant: 'Sampaguita Mart',
              total: Money(48600, 'PHP'),
              confidence: 0.9));
    },
    build: build,
    act: (bloc) => bloc.add(ScanStarted(photo, defaultCategories)),
    expect: () => [
      const ScanInProgress(),
      const ScanSuccess(
        txnId: 't1',
        receiptPath: path,
        result: ScanResult(
            merchant: 'Sampaguita Mart',
            total: Money(48600, 'PHP'),
            confidence: 0.9),
      ),
    ],
  );

  blocTest<ScanBloc, ScanState>(
    'keeps the photo path when Penny fails, so it can still be saved',
    setUp: () {
      when(() => ai.scanReceipt(any(),
              baseCurrency: any(named: 'baseCurrency'),
              categories: any(named: 'categories')))
          .thenThrow(const Failure('Daily AI limit reached. Enter it manually.'));
    },
    build: build,
    act: (bloc) => bloc.add(ScanStarted(photo, defaultCategories)),
    expect: () => [
      const ScanInProgress(),
      const ScanFailure('Daily AI limit reached. Enter it manually.',
          txnId: 't1', receiptPath: path),
    ],
  );
}
