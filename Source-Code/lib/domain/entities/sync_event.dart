/// Types of real-time synchronization events broadcast across group members.
enum SyncActionType {
  groupCreated('Group created'),
  groupUpdated('Group updated'),
  expenseCreated('Expense added'),
  expenseUpdated('Expense updated'),
  expenseDeleted('Expense removed'),
  requestCreated('Request sent'),
  requestApproved('Request approved'),
  requestRejected('Request rejected'),
  requestUpdated('Request updated'),
  paymentUpdated('Payment updated');

  const SyncActionType(this.label);

  final String label;
}

/// Live connectivity state displayed by Splitra's synchronization indicator.
enum SyncStatus {
  live('Live sync'),
  syncing('Syncing...'),
  localLive('Local live sync'),
  error('Sync paused');

  const SyncStatus(this.label);

  final String label;
}

/// Represents a single real-time create, approve, reject, or update event.
class SyncEvent {
  const SyncEvent({
    required this.id,
    required this.action,
    required this.actorName,
    required this.summary,
    required this.timestamp,
    this.groupId,
    this.groupName,
    this.isRemote = false,
  });

  final String id;
  final SyncActionType action;
  final String actorName;
  final String summary;
  final DateTime timestamp;
  final String? groupId;
  final String? groupName;
  final bool isRemote;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action.name,
      'actorName': actorName,
      'summary': summary,
      'timestamp': timestamp.toIso8601String(),
      if (groupId != null) 'groupId': groupId,
      if (groupName != null) 'groupName': groupName,
    };
  }

  factory SyncEvent.fromJson(
    Map<String, dynamic> json, {
    bool isRemote = true,
  }) {
    final parsedAction = SyncActionType.values.firstWhere(
      (value) => value.name == json['action']?.toString(),
      orElse: () => SyncActionType.expenseUpdated,
    );
    return SyncEvent(
      id: json['id']?.toString() ?? '',
      action: parsedAction,
      actorName: json['actorName']?.toString() ?? 'Group member',
      summary: json['summary']?.toString() ?? parsedAction.label,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      groupId: json['groupId']?.toString(),
      groupName: json['groupName']?.toString(),
      isRemote: isRemote,
    );
  }
}
