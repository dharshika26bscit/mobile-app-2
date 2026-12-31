import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/expense_group.dart';
import '../../domain/entities/group_member.dart';
import '../../domain/repositories/group_repository.dart';
import '../datasources/local_storage_service.dart';
import '../models/expense_group_model.dart';

/// Offline-first [GroupRepository] backed by [LocalStorageService].
class LocalGroupRepository implements GroupRepository {
  LocalGroupRepository(this._storage);

  final LocalStorageService? _storage;

  /// Initial showcase groups displayed before the user adds custom ones.
  static List<ExpenseGroup> seedGroups() {
    final now = DateTime.now();
    return [
      ExpenseGroup(
        id: 'GRP-GOA201',
        name: 'Goa Weekend',
        description: 'Villa booking, scooter rentals, beach meals, and fuel.',
        members: const ['You', 'Ananya', 'Rohan', 'Meera', 'Kabir'],
        memberProfiles: [
          GroupMember(
            id: 'MEM-101',
            name: 'You',
            email: 'you@splitra.app',
            role: MemberRole.admin,
            status: ParticipationStatus.active,
            inviteMethod: MemberInviteMethod.manual,
            joinedAt: now.subtract(const Duration(days: 6)),
          ),
          GroupMember(
            id: 'MEM-102',
            name: 'Ananya',
            email: 'ananya@splitra.app',
            role: MemberRole.coAdmin,
            status: ParticipationStatus.active,
            inviteMethod: MemberInviteMethod.email,
            joinedAt: now.subtract(const Duration(days: 5)),
          ),
          GroupMember(
            id: 'MEM-103',
            name: 'Rohan',
            email: 'rohan@splitra.app',
            role: MemberRole.member,
            status: ParticipationStatus.active,
            inviteMethod: MemberInviteMethod.email,
            joinedAt: now.subtract(const Duration(days: 5)),
          ),
          GroupMember(
            id: 'MEM-104',
            name: 'Meera',
            role: MemberRole.member,
            status: ParticipationStatus.active,
            inviteMethod: MemberInviteMethod.manual,
            joinedAt: now.subtract(const Duration(days: 4)),
          ),
          GroupMember(
            id: 'MEM-105',
            name: 'Kabir',
            email: 'kabir@splitra.app',
            role: MemberRole.member,
            status: ParticipationStatus.pending,
            inviteMethod: MemberInviteMethod.inviteLink,
            inviteLink: 'https://splitra.app/join/grp-goa201?code=k8p4m2xa',
            joinedAt: now.subtract(const Duration(days: 2)),
          ),
        ],
        category: ExpenseGroupCategory.trips,
        createdAt: now.subtract(const Duration(days: 6)),
        balance: 1450.00,
        lastActivityLabel: '2h ago',
      ),
      ExpenseGroup(
        id: 'GRP-FLT302',
        name: 'Flat 3B Expenses',
        description: 'Monthly rent utilities, Wi-Fi, electricity, and groceries.',
        members: const ['You', 'Ananya', 'Vikram'],
        category: ExpenseGroupCategory.home,
        createdAt: now.subtract(const Duration(days: 14)),
        balance: -640.00,
        lastActivityLabel: 'Yesterday',
      ),
      ExpenseGroup(
        id: 'GRP-DIN403',
        name: 'Friday Dinners',
        description: 'Weekend dinners, desserts, and cab rides home.',
        members: const ['You', 'Rohan', 'Diya', 'Arjun'],
        category: ExpenseGroupCategory.food,
        createdAt: now.subtract(const Duration(days: 20)),
        balance: 1030.00,
        lastActivityLabel: '3d ago',
      ),
      ExpenseGroup(
        id: 'GRP-COF504',
        name: 'Office Coffee Club',
        description: 'Weekly artisan coffee beans, snacks, and milk supply.',
        members: const ['You', 'Meera', 'Karthik', 'Nisha', 'Dev', 'Priya'],
        category: ExpenseGroupCategory.food,
        createdAt: now.subtract(const Duration(days: 30)),
        balance: 0.00,
        lastActivityLabel: 'Last week',
      ),
    ];
  }

  @override
  List<ExpenseGroup> loadGroups() {
    final raw = _storage?.readString(AppConstants.groupsStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return seedGroups();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return seedGroups();
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => ExpenseGroupModel.fromJson(item).toEntity())
          .toList();
    } on FormatException {
      return seedGroups();
    }
  }

  @override
  Future<void> saveGroups(List<ExpenseGroup> groups) async {
    final storage = _storage;
    if (storage == null) return;
    final payload = groups
        .map((group) => ExpenseGroupModel.fromEntity(group).toJson())
        .toList();
    await storage.writeString(
      AppConstants.groupsStorageKey,
      jsonEncode(payload),
    );
  }
}
