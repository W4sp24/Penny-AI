import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/transaction.dart';
import '../../../data/repositories/transaction_repository.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

DateTime _firstOfMonth(DateTime date) => DateTime(date.year, date.month);

/// Follows one month of transactions and turns them into the numbers the
/// Dashboard shows (FR-20): spent, income and spending per category.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._transactions)
    : super(DashboardState(month: _firstOfMonth(DateTime.now()))) {
    on<DashboardStarted>((event, emit) => _subscribe(state.month));
    on<DashboardMonthChanged>(_onMonthChanged);
    on<DashboardTransactionsChanged>(_onTransactionsChanged);
    on<DashboardLoadFailed>(
      (event, emit) => emit(state.copyWith(status: DashboardStatus.failure)),
    );
  }

  final TransactionRepository _transactions;
  StreamSubscription<List<Transaction>>? _subscription;

  void _subscribe(DateTime month) {
    _subscription?.cancel();
    _subscription = _transactions
        .watch(month)
        .listen(
          (list) => add(DashboardTransactionsChanged(list)),
          onError: (Object _) => add(const DashboardLoadFailed()),
        );
  }

  void _onMonthChanged(
    DashboardMonthChanged event,
    Emitter<DashboardState> emit,
  ) {
    final month = _firstOfMonth(event.month);
    // Same month again only matters as a retry after a failure.
    if (month == state.month && state.status != DashboardStatus.failure) return;
    emit(DashboardState(month: month));
    _subscribe(month);
  }

  void _onTransactionsChanged(
    DashboardTransactionsChanged event,
    Emitter<DashboardState> emit,
  ) {
    var spent = 0;
    var income = 0;
    final perCategory = <String, int>{};

    for (final txn in event.transactions) {
      final minor = txn.baseAmount.minor;
      if (txn.type == TransactionType.expense) {
        spent += minor;
        perCategory[txn.categoryId] = (perCategory[txn.categoryId] ?? 0) + minor;
      } else {
        income += minor;
      }
    }

    final byCategory = [
      for (final entry in perCategory.entries)
        CategoryTotal(entry.key, entry.value),
    ]..sort((a, b) => b.minor.compareTo(a.minor));

    emit(
      state.copyWith(
        status: DashboardStatus.ready,
        transactions: event.transactions,
        spentMinor: spent,
        incomeMinor: income,
        byCategory: byCategory,
      ),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
