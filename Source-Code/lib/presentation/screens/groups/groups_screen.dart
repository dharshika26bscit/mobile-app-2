import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/responsive.dart';
import '../../models/preview_data.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/group_preview_card.dart';
import '../../widgets/splitra_app_bar.dart';

/// Displays shared expense groups with search and category filtering.
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final _searchController = TextEditingController();
  GroupCategory _selectedCategory = GroupCategory.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GroupPreview> get _filteredGroups {
    final q = _query.trim().toLowerCase();
    return PreviewData.groups.where((group) {
      final matchesCategory = _selectedCategory == GroupCategory.all ||
          group.category == _selectedCategory;
      final matchesQuery = q.isEmpty || group.name.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = GroupCategory.all;
    });
  }

  void _showPreviewNotice() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.comingSoonMessage)),
      );
  }

  String _labelForCategory(GroupCategory category) => switch (category) {
        GroupCategory.all => 'All',
        GroupCategory.trips => 'Trips',
        GroupCategory.home => 'Home',
        GroupCategory.food => 'Food',
      };

  @override
  Widget build(BuildContext context) {
    final paddingH = Responsive.horizontalPadding(context);
    final columns = Responsive.gridColumns(context);
    final groups = _filteredGroups;

    return Scaffold(
      appBar: SplitraAppBar(
        title: AppStrings.navGroups,
        subtitle: '${PreviewData.groups.length} active groups',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton.filledTonal(
              tooltip: AppStrings.createGroup,
              onPressed: _showPreviewNotice,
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
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: paddingH),
                itemCount: GroupCategory.values.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final category = GroupCategory.values[index];
                  final selected = category == _selectedCategory;
                  return FilterChip(
                    selected: selected,
                    label: Text(_labelForCategory(category)),
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                  );
                },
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
                                          onTap: _showPreviewNotice,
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
