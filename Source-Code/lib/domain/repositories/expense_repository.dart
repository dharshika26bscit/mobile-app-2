import '../entities/expense_entry.dart';

/// Contract for persisting and loading Splitra expense entries.
abstract interface class ExpenseRepository {
  List<ExpenseEntry> loadExpenses();

  Future<void> saveExpenses(List<ExpenseEntry> expenses);
}
