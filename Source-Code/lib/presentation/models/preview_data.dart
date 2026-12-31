import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// UI-only preview group category for visual design showcase.
enum GroupCategory { all, trips, home, food }

/// Lightweight UI-only model representing a group card preview.
class GroupPreview {
  const GroupPreview({
    required this.name,
    required this.category,
    required this.memberCount,
    required this.balance,
    required this.icon,
    required this.tint,
    required this.lastUpdated,
  });

  final String name;
  final GroupCategory category;
  final int memberCount;
  final double balance;
  final IconData icon;
  final Color tint;
  final String lastUpdated;
}

/// Lightweight UI-only model representing an activity feed entry.
class ActivityPreview {
  const ActivityPreview({
    required this.title,
    required this.groupName,
    required this.paidBy,
    required this.amount,
    required this.dateLabel,
    required this.icon,
    required this.tint,
    required this.isRecent,
    required this.isSettlement,
  });

  final String title;
  final String groupName;
  final String paidBy;
  final double amount;
  final String dateLabel;
  final IconData icon;
  final Color tint;
  final bool isRecent;
  final bool isSettlement;
}

/// Sample UI preview items so screens demonstrate Splitra's polished layout.
/// Replace with domain entities and local repository data in later steps.
abstract final class PreviewData {
  static const double totalOwed = 2480.00;
  static const double totalYouOwe = 640.00;
  static const double netBalance = totalOwed - totalYouOwe;
  static const double monthlySplit = 12450.00;
  static const int pendingRequestsCount = 3;
  static const double pendingRequestsTotal = 1640.00;
  static const int completedPaymentsCount = 4;
  static const double completedPaymentsTotal = 3120.00;
  static const int settlementsCount = 4;

  static const List<GroupPreview> groups = [
    GroupPreview(
      name: 'Goa Weekend',
      category: GroupCategory.trips,
      memberCount: 5,
      balance: 1450.00,
      icon: Icons.beach_access_rounded,
      tint: AppColors.travel,
      lastUpdated: '2h ago',
    ),
    GroupPreview(
      name: 'Flat 3B Expenses',
      category: GroupCategory.home,
      memberCount: 3,
      balance: -640.00,
      icon: Icons.home_work_rounded,
      tint: AppColors.home,
      lastUpdated: 'Yesterday',
    ),
    GroupPreview(
      name: 'Friday Dinners',
      category: GroupCategory.food,
      memberCount: 4,
      balance: 1030.00,
      icon: Icons.restaurant_rounded,
      tint: AppColors.food,
      lastUpdated: '3d ago',
    ),
    GroupPreview(
      name: 'Office Coffee Club',
      category: GroupCategory.food,
      memberCount: 6,
      balance: 0.00,
      icon: Icons.local_cafe_rounded,
      tint: AppColors.utilities,
      lastUpdated: 'Last week',
    ),
  ];

  static const List<ActivityPreview> activities = [
    ActivityPreview(
      title: 'Beachfront Villa Stay',
      groupName: 'Goa Weekend',
      paidBy: 'You paid',
      amount: 1450.00,
      dateLabel: 'Today',
      icon: Icons.hotel_rounded,
      tint: AppColors.travel,
      isRecent: true,
      isSettlement: false,
    ),
    ActivityPreview(
      title: 'Wi-Fi & Electricity',
      groupName: 'Flat 3B Expenses',
      paidBy: 'Ananya paid',
      amount: -640.00,
      dateLabel: 'Yesterday',
      icon: Icons.bolt_rounded,
      tint: AppColors.home,
      isRecent: true,
      isSettlement: false,
    ),
    ActivityPreview(
      title: 'Settled with Rohan',
      groupName: 'Friday Dinners',
      paidBy: 'UPI transfer',
      amount: 520.00,
      dateLabel: '2 days ago',
      icon: Icons.check_circle_rounded,
      tint: AppColors.settled,
      isRecent: true,
      isSettlement: true,
    ),
    ActivityPreview(
      title: 'Wood-fired Pizza Night',
      groupName: 'Friday Dinners',
      paidBy: 'You paid',
      amount: 1030.00,
      dateLabel: 'Last week',
      icon: Icons.local_pizza_rounded,
      tint: AppColors.food,
      isRecent: false,
      isSettlement: false,
    ),
    ActivityPreview(
      title: 'Artisan Coffee Beans',
      groupName: 'Office Coffee Club',
      paidBy: 'Meera paid',
      amount: 0.00,
      dateLabel: '10 days ago',
      icon: Icons.coffee_rounded,
      tint: AppColors.utilities,
      isRecent: false,
      isSettlement: true,
    ),
  ];
}
