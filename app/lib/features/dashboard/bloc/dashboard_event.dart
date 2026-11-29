part of 'dashboard_bloc.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the current month. Dispatched once, when the bloc is created.
final class DashboardStarted extends DashboardEvent {
  const DashboardStarted();
}

/// Switches to another month (any day of it works). Dispatching the current
/// month again retries after a failure.
final class DashboardMonthChanged extends DashboardEvent {
  const DashboardMonthChanged(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

/// Internal: the repository stream emitted a new list.
final class DashboardTransactionsChanged extends DashboardEvent {
  const DashboardTransactionsChanged(this.transactions);

  final List<Transaction> transactions;

  @override
  List<Object?> get props => [transactions];
}

/// Internal: the repository stream reported an error.
final class DashboardLoadFailed extends DashboardEvent {
  const DashboardLoadFailed();
}
