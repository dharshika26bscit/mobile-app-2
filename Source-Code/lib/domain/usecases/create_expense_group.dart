import '../../core/errors/failures.dart';
import '../../core/utils/group_id_generator.dart';
import '../entities/expense_group.dart';

/// Domain use case that validates inputs, deduplicates members, and creates
/// a new [ExpenseGroup] with a guaranteed unique group ID.
class CreateExpenseGroup {
  const CreateExpenseGroup();

  ExpenseGroup call({
    required String name,
    required String description,
    required List<String> members,
    required ExpenseGroupCategory category,
    required Iterable<ExpenseGroup> existingGroups,
    String? preferredId,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      throw const ValidationFailure(
        'Group name must be at least 2 characters.',
      );
    }

    final seenMembers = <String>{};
    final cleanedMembers = <String>[];
    for (final raw in members) {
      final member = raw.trim();
      if (member.isEmpty) continue;
      final normalized = member.toLowerCase();
      if (seenMembers.add(normalized)) {
        cleanedMembers.add(member);
      }
    }

    if (cleanedMembers.isEmpty) {
      throw const ValidationFailure('Add at least one group member.');
    }

    final existingIds = existingGroups.map((g) => g.id).toSet();
    final id = (preferredId != null &&
            preferredId.trim().isNotEmpty &&
            !existingIds.contains(preferredId.trim()))
        ? preferredId.trim()
        : GroupIdGenerator.generate(existingIds: existingIds);

    return ExpenseGroup(
      id: id,
      name: trimmedName,
      description: description.trim(),
      members: List.unmodifiable(cleanedMembers),
      category: category,
      createdAt: DateTime.now(),
      balance: 0.0,
      lastActivityLabel: 'Just now',
    );
  }
}
