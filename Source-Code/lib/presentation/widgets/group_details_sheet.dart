import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_group.dart';
import '../../domain/entities/group_member.dart';
import '../utils/group_style.dart';
import 'add_member_sheet.dart';
import 'category_icon_badge.dart';
import 'member_profile_tile.dart';

/// Bottom sheet displaying full details of an expense group including
/// its copyable unique Group ID, description, member profiles, roles,
/// participation status, and controls to add/manage members.
class GroupDetailsSheet extends StatefulWidget {
  const GroupDetailsSheet({
    super.key,
    required this.group,
    this.onGroupUpdated,
  });

  final ExpenseGroup group;
  final Future<void> Function(ExpenseGroup updated)? onGroupUpdated;

  static Future<void> show(
    BuildContext context,
    ExpenseGroup group, {
    Future<void> Function(ExpenseGroup updated)? onGroupUpdated,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => GroupDetailsSheet(
        group: group,
        onGroupUpdated: onGroupUpdated,
      ),
    );
  }

  @override
  State<GroupDetailsSheet> createState() => _GroupDetailsSheetState();
}

class _GroupDetailsSheetState extends State<GroupDetailsSheet> {
  late ExpenseGroup _group = widget.group;

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _copyId() async {
    await Clipboard.setData(ClipboardData(text: _group.id));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.groupIdCopied)),
      );
  }

  Future<void> _applyUpdate(ExpenseGroup updated) async {
    setState(() => _group = updated);
    await widget.onGroupUpdated?.call(updated);
  }

  Future<void> _openAddMember() async {
    final updated = await AddMemberSheet.show(context, group: _group);
    if (updated == null || !mounted) return;
    await _applyUpdate(updated);
    if (!mounted) return;
    final added = updated.memberProfiles.last;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${added.name} — ${AppStrings.memberAddedMessage}'),
        ),
      );
  }

  Future<void> _changeRole(GroupMember target, MemberRole nextRole) async {
    final updatedProfiles = _group.memberProfiles
        .map((m) => m.id == target.id ? m.copyWith(role: nextRole) : m)
        .toList();
    await _applyUpdate(_group.copyWith(memberProfiles: updatedProfiles));
  }

  Future<void> _changeStatus(
    GroupMember target,
    ParticipationStatus nextStatus,
  ) async {
    final updatedProfiles = _group.memberProfiles
        .map((m) => m.id == target.id ? m.copyWith(status: nextStatus) : m)
        .toList();
    await _applyUpdate(_group.copyWith(memberProfiles: updatedProfiles));
  }

  Future<void> _removeMember(GroupMember target) async {
    if (_group.memberProfiles.length <= 1) return;
    final updatedProfiles =
        _group.memberProfiles.where((m) => m.id != target.id).toList();
    await _applyUpdate(_group.copyWith(memberProfiles: updatedProfiles));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    final (balanceLabel, balanceColor) = switch (_group.balance) {
      > 0 => (
          '+${CurrencyFormatter.format(_group.balance)}',
          AppColors.positiveFor(brightness),
        ),
      < 0 => (
          CurrencyFormatter.format(_group.balance),
          AppColors.negativeFor(brightness),
        ),
      _ => (AppStrings.settledBadge, colors.onSurfaceVariant),
    };

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CategoryIconBadge(
                  icon: GroupStyle.iconFor(_group.category),
                  color: GroupStyle.colorFor(_group.category),
                  size: 52,
                  iconSize: 26,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_group.name, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        '${GroupStyle.labelFor(_group.category)} • Created ${_formatDate(_group.createdAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  Icon(Icons.tag_rounded, size: 18, color: colors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.groupIdLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          _group.id,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: AppStrings.copyGroupIdTooltip,
                    onPressed: _copyId,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                  ),
                ],
              ),
            ),
            if (_group.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.groupDescriptionLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _group.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppStrings.groupMembersLabel} (${_group.memberCount})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(
                        '${_group.activeMemberCount} active • ${_group.pendingMemberCount} pending',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: balanceColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    balanceLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: balanceColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final member in _group.memberProfiles) ...[
              MemberProfileTile(
                member: member,
                canRemove: _group.memberProfiles.length > 1,
                onRoleChanged: (role) => _changeRole(member, role),
                onStatusChanged: (status) => _changeStatus(member, status),
                onRemove: () => _removeMember(member),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.xs),
            FilledButton.tonalIcon(
              onPressed: _openAddMember,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text(AppStrings.addMemberConfirmCta),
            ),
          ],
        ),
      ),
    );
  }
}
