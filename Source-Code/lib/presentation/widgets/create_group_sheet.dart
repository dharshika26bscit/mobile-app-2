import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/errors/failures.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/group_id_generator.dart';
import '../../domain/entities/expense_group.dart';
import '../../domain/usecases/create_expense_group.dart';
import '../utils/group_style.dart';
import 'category_icon_badge.dart';

/// Modal bottom sheet allowing users to create a new shared expense group
/// with name, description, category, members, and an auto-generated unique ID.
class CreateGroupSheet extends StatefulWidget {
  const CreateGroupSheet({
    super.key,
    required this.existingGroups,
    this.initialMember,
  });

  final List<ExpenseGroup> existingGroups;
  final String? initialMember;

  static Future<ExpenseGroup?> show(
    BuildContext context, {
    required List<ExpenseGroup> existingGroups,
    String? initialMember,
  }) {
    return showModalBottomSheet<ExpenseGroup>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CreateGroupSheet(
        existingGroups: existingGroups,
        initialMember: initialMember,
      ),
    );
  }

  @override
  State<CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<CreateGroupSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _memberController = TextEditingController();
  final _createGroupUseCase = const CreateExpenseGroup();

  late final String _generatedGroupId = GroupIdGenerator.generate(
    existingIds: widget.existingGroups.map((g) => g.id).toSet(),
  );

  ExpenseGroupCategory _selectedCategory = ExpenseGroupCategory.trips;
  late final List<String> _members = [
    if (widget.initialMember != null && widget.initialMember!.trim().isNotEmpty)
      widget.initialMember!.trim()
    else
      'You',
  ];
  String? _membersError;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _memberController.dispose();
    super.dispose();
  }

  void _addMembersFromInput() {
    final raw = _memberController.text;
    if (raw.trim().isEmpty) return;

    final existingLower = _members.map((m) => m.toLowerCase()).toSet();
    final parts = raw.split(',');
    var added = false;

    for (final part in parts) {
      final candidate = part.trim();
      if (candidate.isEmpty) continue;
      if (existingLower.add(candidate.toLowerCase())) {
        _members.add(candidate);
        added = true;
      }
    }

    _memberController.clear();
    if (added) {
      setState(() => _membersError = null);
    }
  }

  void _removeMember(String member) {
    setState(() {
      _members.remove(member);
      if (_members.isEmpty) {
        _membersError = AppStrings.membersRequiredError;
      }
    });
  }

  void _submit() {
    // Allow submitting even if the user typed a member without pressing Add.
    if (_memberController.text.trim().isNotEmpty) {
      _addMembersFromInput();
    }

    final formValid = _formKey.currentState?.validate() ?? false;
    if (_members.isEmpty) {
      setState(() => _membersError = AppStrings.membersRequiredError);
      return;
    }
    if (!formValid) return;

    try {
      final group = _createGroupUseCase(
        name: _nameController.text,
        description: _descriptionController.text,
        members: _members,
        category: _selectedCategory,
        existingGroups: widget.existingGroups,
        preferredId: _generatedGroupId,
      );
      Navigator.of(context).pop(group);
    } on ValidationFailure catch (failure) {
      setState(() => _membersError = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                    icon: Icons.group_add_rounded,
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
                          AppStrings.createGroupTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          AppStrings.createGroupSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // Live preview of the generated unique Group ID.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    Icon(Icons.tag_rounded, size: 18, color: colors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        '${AppStrings.groupIdLabel}: $_generatedGroupId',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: AppStrings.groupNameLabel,
                  hintText: AppStrings.groupNameHint,
                  prefixIcon: Icon(Icons.groups_outlined),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return 'Please enter a group name';
                  if (trimmed.length < 2) {
                    return 'Group name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descriptionController,
                textInputAction: TextInputAction.next,
                maxLines: 2,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: AppStrings.groupDescriptionLabel,
                  hintText: AppStrings.groupDescriptionHint,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.groupCategoryLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: ExpenseGroupCategory.values.map((category) {
                  final selected = category == _selectedCategory;
                  return ChoiceChip(
                    selected: selected,
                    avatar: Icon(
                      GroupStyle.iconFor(category),
                      size: 16,
                      color: selected
                          ? colors.onPrimaryContainer
                          : GroupStyle.colorFor(category),
                    ),
                    label: Text(GroupStyle.labelFor(category)),
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.groupMembersLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _memberController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addMembersFromInput(),
                      decoration: const InputDecoration(
                        hintText: AppStrings.groupMemberHint,
                        prefixIcon: Icon(Icons.person_add_alt_1_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    height: 50,
                    child: FilledButton.tonal(
                      onPressed: _addMembersFromInput,
                      child: const Text(AppStrings.addMemberCta),
                    ),
                  ),
                ],
              ),
              if (_membersError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _membersError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
              ],
              if (_members.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _members.map((member) {
                    return InputChip(
                      avatar: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        child: Text(
                          member[0].toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      label: Text(member),
                      onDeleted: () => _removeMember(member),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded),
                label: const Text(AppStrings.createGroupCta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
