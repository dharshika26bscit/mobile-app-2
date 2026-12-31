/// Centralized Cloud Firestore collection and field names for Splitra.
///
/// Security rules in `firestore.rules` enforce authentication and owner/member
/// isolation across all five collections.
abstract final class FirestoreCollections {
  static const String users = 'users';
  static const String groups = 'groups';
  static const String expenses = 'expenses';
  static const String expenseRequests = 'expense_requests';
  static const String payments = 'payments';
  static const String syncEvents = 'sync_events';

  // Common metadata fields validated by security rules
  static const String ownerUidField = 'ownerUid';
  static const String memberUidsField = 'memberUids';
  static const String updatedAtField = 'updatedAt';
}
