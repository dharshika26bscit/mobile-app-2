import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/expense_group.dart';

/// Maps domain [ExpenseGroupCategory] values to consistent icons, tints, and labels.
abstract final class GroupStyle {
  static String labelFor(ExpenseGroupCategory category) => switch (category) {
        ExpenseGroupCategory.trips => 'Trips',
        ExpenseGroupCategory.home => 'Home',
        ExpenseGroupCategory.food => 'Food',
        ExpenseGroupCategory.other => 'Other',
      };

  static IconData iconFor(ExpenseGroupCategory category) => switch (category) {
        ExpenseGroupCategory.trips => Icons.beach_access_rounded,
        ExpenseGroupCategory.home => Icons.home_work_rounded,
        ExpenseGroupCategory.food => Icons.restaurant_rounded,
        ExpenseGroupCategory.other => Icons.groups_rounded,
      };

  static Color colorFor(ExpenseGroupCategory category) => switch (category) {
        ExpenseGroupCategory.trips => AppColors.travel,
        ExpenseGroupCategory.home => AppColors.home,
        ExpenseGroupCategory.food => AppColors.food,
        ExpenseGroupCategory.other => AppColors.primarySeed,
      };
}
