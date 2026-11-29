part of 'dashboard_bloc.dart';

enum DashboardStatus { loading, ready, failure }

/// Spending in one category for the month, in base-currency minor units.
class CategoryTotal extends Equatable {
  const CategoryTotal(this.categoryId, this.minor);

  final String categoryId;
  final int minor;

  @override
  List<Object?> get props => [categoryId, minor];
}

class DashboardState extends Equatable {
  const DashboardState({
    required this.month,
    this.status = DashboardStatus.loading,
    this.transactions = const [],
    this.spentMinor = 0,
    this.incomeMinor = 0,
    this.byCategory = const [],
  });

  /// First day of the month being shown.
  final DateTime month;
  final DashboardStatus status;

  /// Newest first, as the repository returns them.
  final List<Transaction> transactions;
  final int spentMinor;
  final int incomeMinor;

  /// Biggest spend first.
  final List<CategoryTotal> byCategory;

  int get netMinor => incomeMinor - spentMinor;

  DashboardState copyWith({
    DashboardStatus? status,
    List<Transaction>? transactions,
    int? spentMinor,
    int? incomeMinor,
    List<CategoryTotal>? byCategory,
  }) {
    return DashboardState(
      month: month,
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      spentMinor: spentMinor ?? this.spentMinor,
      incomeMinor: incomeMinor ?? this.incomeMinor,
      byCategory: byCategory ?? this.byCategory,
    );
  }

  @override
  List<Object?> get props => [
    month,
    status,
    transactions,
    spentMinor,
    incomeMinor,
    byCategory,
  ];
}
