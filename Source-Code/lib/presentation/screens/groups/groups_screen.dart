import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_group.dart';
import '../../utils/group_style.dart';
import '../../widgets/create_group_sheet.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/group_details_sheet.dart';
import '../../widgets/group_preview_card.dart';
import '../../widgets/splitra_app_bar.dart';

/// Displays all shared expense groups with creation, unique group ID display,
/// search, category filtering, and group detail view.
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({
    super.key,
    required this.groups,
    required this.onCreateGroup,
    this.onUpdateGroup,
    this.initialMember,
  });

  final List<ExpenseGroup> groups;
  final Future<void> Function(ExpenseGroup group) onCreateGroup;
  final Future<void> Function(ExpenseGroup group)? onUpdateGroup;
  final String? initialMember;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _searchController = TextEditingController();
  ExpenseGroupCategory? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExpenseGroup> get _filteredGroups {
    final q = _query.trim().toLowerCase();
    return widget.groups.where((group) {
      final matchesCategory =
          _selectedCategory == null || group.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          group.name.toLowerCase().contains(q) ||
          group.description.toLowerCase().contains(q) ||
          group.id.toLowerCase().contains(q) ||
          group.members.any((member) => member.toLowerCase().contains(q));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
    });
  }

  Future<void> _openCreateGroup() async {
    final created = await CreateGroupSheet.show(
      context,
      existingGroups: widget.groups,
      initialMember: widget.initialMember,
    );
    if (created == null || !mounted) return;
    await widget.onCreateGroup(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Created "${created.name}" (${created.id})'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final paddingH = Responsive.horizontalPadding(context);
    final columns = Responsive.gridColumns(context);
    final groups = _filteredGroups;

    return Scaffold(
      appBar: SplitraAppBar(
        title: AppStrings.navGroups,
        subtitle:
            '${widget.groups.length} ${widget.groups.length == 1 ? 'active group' : 'active groups'}',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton.filledTonal(
              tooltip: AppStrings.createGroupTitle,
              onPressed: _openCreateGroup,
              icon: const Icon(Icons.group_add_rounded),
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                paddingH,
                AppSpacing.sm,
                paddingH,
                AppSpacing.md,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: AppStrings.searchGroupsHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: AppStrings.clearFilter,
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: paddingH),
                children: [
                  FilterChip(
                    selected: _selectedCategory == null,
                    label: const Text('All'),
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  for (final category in ExpenseGroupCategory.values) ...[
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      selected: _selectedCategory == category,
                      label: Text(GroupStyle.labelFor(category)),
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: groups.isEmpty
                  ? EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: AppStrings.noMatchingGroupsTitle,
                      message: AppStrings.noMatchingGroupsMessage,
                      actionLabel: AppStrings.clearFilter,
                      onAction: _clearFilters,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        paddingH,
                        AppSpacing.xs,
                        paddingH,
                        100,
                      ),
                      children: [
                        for (var i = 0; i < groups.length; i += columns) ...[
                          Row(
                            children: [
                              for (var c = 0; c < columns; c++) ...[
                                Expanded(
                                  child: i + c < groups.length
                                      ? GroupPreviewCard(
                                          group: groups[i + c],
                                          onTap: () => GroupDetailsSheet.show(
                                            context,
                                            groups[i + c],
                                            onGroupUpdated:
                                                widget.onUpdateGroup,
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                if (c < columns - 1)
                                  const SizedBox(width: AppSpacing.md),
                              ],
                            ],
                          ),
                          if (i + columns < groups.length)
                            const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
