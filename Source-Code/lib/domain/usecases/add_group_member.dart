import 'dart:math';

import '../../core/errors/failures.dart';
import '../../core/utils/validators.dart';
import '../entities/expense_group.dart';
import '../entities/group_member.dart';

/// Generates group invitation links and adds members by name, email, or link.
class AddGroupMember {
  const AddGroupMember();

  static const String _codeChars = 'abcdefghjkmnpqrstuvwxyz23456789';
  static final Random _random = Random();

  static String generateInviteLink(String groupId, {Random? random}) {
    final rng = random ?? _random;
    final codeBuffer = StringBuffer();
    for (var i = 0; i < 8; i++) {
      codeBuffer.write(_codeChars[rng.nextInt(_codeChars.length)]);
    }
    final cleanId = groupId.trim().toLowerCase();
    return 'https://splitra.app/join/$cleanId?code=$codeBuffer';
  }

  static String _generateMemberId(Set<String> existingIds) {
    for (var attempt = 0; attempt < 30; attempt++) {
      final code = 100000 + _random.nextInt(899999);
      final id = 'MEM-$code';
      if (!existingIds.contains(id)) return id;
    }
    return 'MEM-${DateTime.now().microsecondsSinceEpoch}';
  }

  static String _deriveNameFromEmail(String email) {
    final local = email.split('@').first;
    final words = local
        .split(RegExp(r'[._\-+]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .toList();
    return words.isEmpty ? 'Invited member' : words.join(' ');
  }

  /// Adds a member using [method] and returns the updated [ExpenseGroup].
  ExpenseGroup call({
    required ExpenseGroup group,
    required MemberInviteMethod method,
    String? name,
    String? email,
    String? inviteLink,
    MemberRole role = MemberRole.member,
  }) {
    final trimmedName = name?.trim() ?? '';
    final trimmedEmail = email?.trim().toLowerCase() ?? '';
    final trimmedLink = inviteLink?.trim() ?? '';

    late final String resolvedName;
    late final String? resolvedEmail;
    late final String? resolvedLink;
    late final ParticipationStatus resolvedStatus;

    switch (method) {
      case MemberInviteMethod.manual:
        if (trimmedName.length < 2) {
          throw const ValidationFailure('Name must be at least 2 characters.');
        }
        if (trimmedEmail.isNotEmpty &&
            Validators.validateEmail(trimmedEmail) != null) {
          throw const ValidationFailure('Enter a valid email address.');
        }
        resolvedName = trimmedName;
        resolvedEmail = trimmedEmail.isEmpty ? null : trimmedEmail;
        resolvedLink = null;
        resolvedStatus = ParticipationStatus.active;

      case MemberInviteMethod.email:
        final emailError = Validators.validateEmail(trimmedEmail);
        if (emailError != null) {
          throw ValidationFailure(emailError);
        }
        resolvedName = trimmedName.length >= 2
            ? trimmedName
            : _deriveNameFromEmail(trimmedEmail);
        resolvedEmail = trimmedEmail;
        resolvedLink = null;
        resolvedStatus = ParticipationStatus.pending;

      case MemberInviteMethod.inviteLink:
        final link = trimmedLink.isNotEmpty
            ? trimmedLink
            : generateInviteLink(group.id);
        final uri = Uri.tryParse(link);
        if (uri == null ||
            !uri.hasScheme ||
            !uri.hasAuthority ||
            (uri.scheme != 'https' && uri.scheme != 'http')) {
          throw const ValidationFailure('Enter a valid invitation link URL.');
        }
        resolvedName = trimmedName.length >= 2
            ? trimmedName
            : 'Link invite #${group.memberCount + 1}';
        resolvedEmail = trimmedEmail.isEmpty ? null : trimmedEmail;
        resolvedLink = link;
        resolvedStatus = ParticipationStatus.pending;
    }

    // Deduplicate against existing group members.
    if (resolvedEmail != null) {
      final emailExists = group.memberProfiles.any(
        (m) => m.email?.toLowerCase() == resolvedEmail,
      );
      if (emailExists) {
        throw const ValidationFailure('A member with this email already exists.');
      }
    } else if (method == MemberInviteMethod.manual) {
      final nameExists = group.memberProfiles.any(
        (m) => m.name.toLowerCase() == resolvedName.toLowerCase(),
      );
      if (nameExists) {
        throw const ValidationFailure('This member is already in the group.');
      }
    }

    final existingIds = group.memberProfiles.map((m) => m.id).toSet();
    final newMember = GroupMember(
      id: _generateMemberId(existingIds),
      name: resolvedName,
      email: resolvedEmail,
      role: role,
      status: resolvedStatus,
      inviteMethod: method,
      inviteLink: resolvedLink,
      joinedAt: DateTime.now(),
    );

    final updatedProfiles = [...group.memberProfiles, newMember];
    return group.copyWith(
      memberProfiles: updatedProfiles,
      lastActivityLabel: 'Just now',
    );
  }
}
