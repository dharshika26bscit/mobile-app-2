import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/group_member.dart';

/// Displays a member's profile, role badge, participation status,
/// and quick actions for updating role, status, invite link, or removal.
class MemberProfileTile extends StatelessWidget {
  const MemberProfileTile({
    super.key,
    required this.member,
    this.canRemove = true,
    this.onRoleChanged,
    this.onStatusChanged,
    this.onRemove,
  });

  final GroupMember member;
  final bool canRemove;
  final ValueChanged<MemberRole>? onRoleChanged;
  final ValueChanged<ParticipationStatus>? onStatusChanged;
  final VoidCallback? onRemove;

  static String roleLabel(MemberRole role) => switch (role) {
        MemberRole.admin => 'Admin',
        MemberRole.coAdmin => 'Co-admin',
        MemberRole.member => 'Member',
      };

  static Color roleColor(MemberRole role) => switch (role) {
        MemberRole.admin => AppColors.primarySeed,
        MemberRole.coAdmin => AppColors.travel,
        MemberRole.member => AppColors.neutral,
      };

  static String statusLabel(ParticipationStatus status) => switch (status) {
        ParticipationStatus.active => 'Active',
        ParticipationStatus.pending => 'Pending',
        ParticipationStatus.declined => 'Declined',
      };

  static Color statusColor(ParticipationStatus status, Brightness brightness) =>
      switch (status) {
        ParticipationStatus.active => AppColors.positiveFor(brightness),
        ParticipationStatus.pending => AppColors.accent,
        ParticipationStatus.declined => AppColors.negativeFor(brightness),
      };

  static Color _avatarColor(MemberRole role, String name) {
    if (role == MemberRole.admin) return AppColors.primarySeed;
    final palette = [
      AppColors.travel,
      AppColors.food,
      AppColors.home,
      AppColors.utilities,
      AppColors.settled,
    ];
    return palette[name.hashCode.abs() % palette.length];
  }

  String _subtitleText() {
    if (member.email != null && member.email!.trim().isNotEmpty) {
      return member.email!;
    }
    return switch (member.inviteMethod) {
      MemberInviteMethod.inviteLink => 'Invited via link',
      MemberInviteMethod.email => 'Invited via email',
      MemberInviteMethod.manual => 'Added manually',
    };
  }

  Future<void> _copyInviteLink(BuildContext context) async {
    final link = member.inviteLink;
    if (link == null || link.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.inviteLinkCopied)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;

    final rColor = roleColor(member.role);
    final sColor = statusColor(member.status, brightness);
    final avatarBg = _avatarColor(member.role, member.name);

    final hasActions = onRoleChanged != null ||
        onStatusChanged != null ||
        (member.inviteLink != null && member.inviteLink!.isNotEmpty) ||
        (canRemove && onRemove != null);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: avatarBg.withValues(alpha: 0.16),
            child: Text(
              member.initials,
              style: TextStyle(
                color: avatarBg,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  _subtitleText(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs + 1),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _MiniBadge(
                      label: roleLabel(member.role),
                      color: rColor,
                      icon: member.role == MemberRole.admin
                          ? Icons.shield_rounded
                          : Icons.badge_outlined,
                    ),
                    _MiniBadge(
                      label: statusLabel(member.status),
                      color: sColor,
                      icon: switch (member.status) {
                        ParticipationStatus.active =>
                          Icons.check_circle_rounded,
                        ParticipationStatus.pending =>
                          Icons.schedule_rounded,
                        ParticipationStatus.declined => Icons.cancel_rounded,
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasActions)
            PopupMenuButton<String>(
              tooltip: 'Member options',
              icon: Icon(
                Icons.more_vert_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
              onSelected: (value) {
                switch (value) {
                  case 'role_admin':
                    onRoleChanged?.call(MemberRole.admin);
                  case 'role_coadmin':
                    onRoleChanged?.call(MemberRole.coAdmin);
                  case 'role_member':
                    onRoleChanged?.call(MemberRole.member);
                  case 'status_active':
                    onStatusChanged?.call(ParticipationStatus.active);
                  case 'status_pending':
                    onStatusChanged?.call(ParticipationStatus.pending);
                  case 'status_declined':
                    onStatusChanged?.call(ParticipationStatus.declined);
                  case 'copy_link':
                    _copyInviteLink(context);
                  case 'remove':
                    onRemove?.call();
                }
              },
              itemBuilder: (context) => [
                if (onRoleChanged != null) ...[
                  const PopupMenuItem(
                    value: 'role_admin',
                    child: Text('Set role: Admin'),
                  ),
                  const PopupMenuItem(
                    value: 'role_coadmin',
                    child: Text('Set role: Co-admin'),
                  ),
                  const PopupMenuItem(
                    value: 'role_member',
                    child: Text('Set role: Member'),
                  ),
                ],
                if (onStatusChanged != null) ...[
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'status_active',
                    child: Text('Mark Active'),
                  ),
                  const PopupMenuItem(
                    value: 'status_pending',
                    child: Text('Mark Pending'),
                  ),
                  const PopupMenuItem(
                    value: 'status_declined',
                    child: Text('Mark Declined'),
                  ),
                ],
                if (member.inviteLink != null &&
                    member.inviteLink!.isNotEmpty) ...[
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'copy_link',
                    child: Text(AppStrings.copyInviteLink),
                  ),
                ],
                if (canRemove && onRemove != null) ...[
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(
                      AppStrings.removeMember,
                      style: TextStyle(color: colors.error),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
