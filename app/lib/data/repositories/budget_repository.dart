import '../models/budget.dart';

abstract class BudgetRepository {
  Stream<Budget?> watchBudget(String month); // FR-19
  Future<void> save(Budget budget); // FR-19
}
