import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/errors/failures.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/expense_group.dart';
import '../../domain/entities/group_member.dart';
import '../../domain/usecases/add_group_member.dart';
import 'category_icon_badge.dart';
import 'member_profile_tile.dart';

/// Modal bottom sheet supporting adding group members by name, email,
/// or generated invitation link with role selection.
class AddMemberSheet extends StatefulWidget {
  const AddMemberSheet({super.key, required this.group});

  final ExpenseGroup group;

  static Future<ExpenseGroup?> show(
    BuildContext context, {
    required ExpenseGroup group,
  }) {
    return showModalBottomSheet<ExpenseGroup>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddMemberSheet(group: group),
    );
  }

  @override
  State<AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<AddMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _addMemberUseCase = const AddGroupMember();

  MemberInviteMethod _method = MemberInviteMethod.manual;
  MemberRole _selectedRole = MemberRole.member;
  late String _inviteLink = AddGroupMember.generateInviteLink(widget.group.id);
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _regenerateLink() {
    setState(() {
      _inviteLink = AddGroupMember.generateInviteLink(widget.group.id);
      _errorText = null;
    });
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _inviteLink));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.inviteLinkCopied)),
      );
  }

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    try {
      final updated = _addMemberUseCase(
        group: widget.group,
        method: _method,
        name: _nameController.text,
        email: _emailController.text,
        inviteLink: _method == MemberInviteMethod.inviteLink
            ? _inviteLink
            : null,
        role: _selectedRole,
      );
      Navigator.of(context).pop(updated);
    } on ValidationFailure catch (failure) {
      setState(() => _errorText = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final submitLabel = switch (_method) {
      MemberInviteMethod.manual => AppStrings.addMemberConfirmCta,
      MemberInviteMethod.email => AppStrings.sendInviteCta,
      MemberInviteMethod.inviteLink => AppStrings.saveInviteLinkCta,
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const CategoryIconBadge(
                    icon: Icons.person_add_alt_1_rounded,
                    color: AppColors.primarySeed,
                    size: 44,
                    iconSize: 22,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.addMemberTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          AppStrings.addMemberSubtitle,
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
              SegmentedButton<MemberInviteMethod>(
                segments: const [
                  ButtonSegment(
                    value: MemberInviteMethod.manual,
                    icon: Icon(Icons.person_outline_rounded, size: 17),
                    label: Text(AppStrings.inviteByName),
                  ),
                  ButtonSegment(
                    value: MemberInviteMethod.email,
                    icon: Icon(Icons.email_outlined, size: 17),
                    label: Text(AppStrings.inviteByEmail),
                  ),
                  ButtonSegment(
                    value: MemberInviteMethod.inviteLink,
                    icon: Icon(Icons.link_rounded, size: 17),
                    label: Text(AppStrings.inviteByLink),
                  ),
                ],
                selected: {_method},
                onSelectionChanged: (selection) {
                  setState(() {
                    _method = selection.first;
                    _errorText = null;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_method == MemberInviteMethod.manual) ...[
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: AppStrings.fullNameLabel,
                    hintText: 'e.g. Karthik Nair',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: Validators.validateName,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Email (optional)',
                    hintText: AppStrings.emailHint,
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) return null;
                    return Validators.validateEmail(trimmed);
                  },
                ),
              ] else if (_method == MemberInviteMethod.email) ...[
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: AppStrings.emailLabel,
                    hintText: AppStrings.emailHint,
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Display name (optional)',
                    hintText: 'Auto-filled from email if blank',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.link_rounded,
                            size: 18,
                            color: colors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              AppStrings.inviteLinkLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Generate new link',
                            onPressed: _regenerateLink,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SelectableText(
                        _inviteLink,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: _copyLink,
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text(AppStrings.copyInviteLink),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 38),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Invitee label (optional)',
                    hintText: 'e.g. College friend',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.memberRoleLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: MemberRole.values.map((role) {
                  final selected = role == _selectedRole;
                  return ChoiceChip(
                    selected: selected,
                    label: Text(MemberProfileTile.roleLabel(role)),
                    onSelected: (_) => setState(() => _selectedRole = role),
                  );
                }).toList(),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _submit,
                icon: Icon(switch (_method) {
                  MemberInviteMethod.manual => Icons.person_add_rounded,
                  MemberInviteMethod.email => Icons.send_rounded,
                  MemberInviteMethod.inviteLink => Icons.add_link_rounded,
                }),
                label: Text(submitLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
