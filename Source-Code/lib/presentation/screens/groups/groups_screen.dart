import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/splitra_app_bar.dart';

/// Displays the user's shared expense groups.
class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.comingSoonMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SplitraAppBar(
        title: AppStrings.navGroups,
        actions: [
          IconButton(
            tooltip: AppStrings.createGroup,
            onPressed: () => _showComingSoon(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: EmptyStateView(
        icon: Icons.groups_outlined,
        title: AppStrings.noGroupsTitle,
        message: AppStrings.noGroupsMessage,
        actionLabel: AppStrings.createGroup,
        onAction: () => _showComingSoon(context),
      ),
    );
  }
}
