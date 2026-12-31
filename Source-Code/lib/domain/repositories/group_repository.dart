import '../entities/expense_group.dart';

/// Contract for persisting and retrieving Splitra expense groups.
abstract interface class GroupRepository {
  List<ExpenseGroup> loadGroups();

  Future<void> saveGroups(List<ExpenseGroup> groups);
}
