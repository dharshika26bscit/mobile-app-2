import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/splitra_app_bar.dart';

/// Displays recent shared expenses and settlement activity.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: SplitraAppBar(title: AppStrings.navActivity),
      body: EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: AppStrings.noActivityTitle,
        message: AppStrings.noActivityMessage,
      ),
    );
  }
}
