import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/category_icon_badge.dart';
import '../../widgets/section_header.dart';
import '../../widgets/splitra_app_bar.dart';

/// Polished profile and preferences screen with theme mode switcher.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.userName,
    this.userEmail,
    this.activeRemindersCount = 0,
    this.onOpenReminders,
    this.onSignOut,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final String? userName;
  final String? userEmail;
  final int activeRemindersCount;
  final VoidCallback? onOpenReminders;
  final VoidCallback? onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _remindersEnabled = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final paddingH = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: const SplitraAppBar(title: AppStrings.profileTitle),
      body: ResponsiveContainer(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            paddingH,
            AppSpacing.sm,
            paddingH,
            100,
          ),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDeep, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (widget.userName != null &&
                                    widget.userName!.trim().isNotEmpty)
                                ? widget.userName!
                                : AppConstants.appName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            (widget.userEmail != null &&
                                    widget.userEmail!.trim().isNotEmpty)
                                ? widget.userEmail!
                                : AppStrings.profileSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                      child: Text(
                        'v${AppConstants.appVersion}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: AppStrings.appearance),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CategoryIconBadge(
                        icon: Icons.palette_outlined,
                        color: AppColors.primarySeed,
                        size: 38,
                        iconSize: 20,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          AppStrings.themeModeLabel,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded, size: 18),
                          label: Text(AppStrings.themeSystem),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 18),
                          label: Text(AppStrings.themeLight),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 18),
                          label: Text(AppStrings.themeDark),
                        ),
                      ],
                      selected: {widget.themeMode},
                      onSelectionChanged: (selection) {
                        widget.onThemeModeChanged(selection.first);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: AppStrings.preferences),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    secondary: const CategoryIconBadge(
                      icon: Icons.notifications_active_outlined,
                      color: AppColors.accent,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.notifications),
                    subtitle: const Text(AppStrings.notificationsSubtitle),
                    value: _remindersEnabled,
                    onChanged: (value) =>
                        setState(() => _remindersEnabled = value),
                  ),
                  if (widget.onOpenReminders != null) ...[
                    const Divider(height: 1, indent: 70),
                    ListTile(
                      leading: const CategoryIconBadge(
                        icon: Icons.alarm_rounded,
                        color: AppColors.primarySeed,
                        size: 38,
                        iconSize: 20,
                      ),
                      title: const Text(AppStrings.remindersTitle),
                      subtitle: Text(
                        widget.activeRemindersCount > 0
                            ? '${widget.activeRemindersCount} active reminders'
                            : 'View reminder history',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: widget.onOpenReminders,
                    ),
                  ],
                  const Divider(height: 1, indent: 70),
                  ListTile(
                    leading: const CategoryIconBadge(
                      icon: Icons.currency_rupee_rounded,
                      color: AppColors.settled,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.defaultCurrency),
                    trailing: Text(
                      AppConstants.defaultCurrencyCode,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: AppStrings.aboutSplitra),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const CategoryIconBadge(
                      icon: Icons.info_outline_rounded,
                      color: AppColors.travel,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.appVersionLabel),
                    trailing: Text(
                      AppConstants.appVersion,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 70),
                  ListTile(
                    leading: const CategoryIconBadge(
                      icon: Icons.layers_outlined,
                      color: AppColors.home,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.architectureLabel),
                    trailing: Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.positiveFor(theme.brightness),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.onSignOut != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: CategoryIconBadge(
                    icon: Icons.logout_rounded,
                    color: AppColors.negativeFor(theme.brightness),
                    size: 38,
                    iconSize: 20,
                  ),
                  title: Text(
                    AppStrings.signOut,
                    style: TextStyle(
                      color: AppColors.negativeFor(theme.brightness),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(AppStrings.signOutSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: widget.onSignOut,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
