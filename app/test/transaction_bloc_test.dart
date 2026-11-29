import 'package:app/core/money/money.dart';
import 'package:app/data/models/transaction.dart';
import 'package:app/data/repositories/transaction_repository.dart';
import 'package:app/features/transactions/bloc/transactions_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late MockTransactionRepository repo;
  final date = DateTime(2026, 11, 18, 9, 42);

  setUpAll(() {
    registerFallbackValue(Transaction(
      id: 'x',
      type: TransactionType.expense,
      amount: const Money(1, 'PHP'),
      baseAmount: const Money(1, 'PHP'),
      fxDate: '2026-11-18',
      categoryId: 'food',
      date: date,
    ));
  });

  setUp(() {
    repo = MockTransactionRepository();
    when(() => repo.newId()).thenReturn('t1');
    when(() => repo.add(any())).thenAnswer((_) async {});
  });

  TransactionSaveRequested request(String amount, {String? categoryId = 'food'}) =>
      TransactionSaveRequested(
        type: TransactionType.expense,
        amountText: amount,
        categoryId: categoryId,
        merchant: ' Jollibee ',
        note: '',
        date: date,
      );

  blocTest<TransactionBloc, TransactionState>(
    'saves a new transaction in centavos',
    build: () => TransactionBloc(transactionRepository: repo, baseCurrency: 'PHP'),
    act: (bloc) => bloc.add(request('180.50')),
    expect: () => [const TransactionSaving(), isA<TransactionSaved>()],
    verify: (_) {
      final saved = verify(() => repo.add(captureAny())).captured.single
          as Transaction;
      expect(saved.id, 't1');
      expect(saved.amount, const Money(18050, 'PHP'));
      expect(saved.merchant, 'Jollibee');
      expect(saved.fxDate, '2026-11-18');
    },
  );

  blocTest<TransactionBloc, TransactionState>(
    'rejects an amount that is not a number',
    build: () => TransactionBloc(transactionRepository: repo, baseCurrency: 'PHP'),
    act: (bloc) => bloc.add(request('abc')),
    expect: () => [isA<TransactionFailure>()],
  );

  blocTest<TransactionBloc, TransactionState>(
    'asks for a category when none is picked',
    build: () => TransactionBloc(transactionRepository: repo, baseCurrency: 'PHP'),
    act: (bloc) => bloc.add(request('180', categoryId: null)),
    expect: () => [const TransactionFailure('Pick a category.')],
  );
}
