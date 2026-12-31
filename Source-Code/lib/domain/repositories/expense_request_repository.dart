import '../entities/expense_request.dart';

/// Contract for loading and persisting shared expense requests.
abstract interface class ExpenseRequestRepository {
  List<ExpenseRequest> loadRequests();

  Future<void> saveRequests(List<ExpenseRequest> requests);
}
