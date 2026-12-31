import 'package:material_ui/material_ui.dart';

import '../../../core/config/firebase_bootstrap.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/user_profile.dart';
import '../../widgets/app_card.dart';
import '../../widgets/category_icon_badge.dart';
import '../../widgets/change_password_sheet.dart';
import '../../widgets/edit_profile_sheet.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/profile_photo_sheet.dart';
import '../../widgets/section_header.dart';
import '../../widgets/splitra_app_bar.dart';
import '../../widgets/theme_switcher_button.dart';

/// User profile screen with profile photo, personal details, edit profile,
/// change password, theme switcher, preferences, and logout confirmation.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.profile,
    this.userName,
    this.userEmail,
    this.onUpdateProfile,
    this.onVerifyCurrentPassword,
    this.onChangePassword,
    this.activeRemindersCount = 0,
    this.onOpenReminders,
    this.onSignOut,
    this.cloudStatusLabel,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final UserProfile? profile;
  final String? userName;
  final String? userEmail;
  final Future<void> Function(UserProfile updated)? onUpdateProfile;
  final bool Function(String currentPassword)? onVerifyCurrentPassword;
  final Future<void> Function(String newPassword)? onChangePassword;
  final int activeRemindersCount;
  final VoidCallback? onOpenReminders;
  final VoidCallback? onSignOut;
  final String? cloudStatusLabel;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _remindersEnabled = true;

  UserProfile get _effectiveProfile {
    if (widget.profile != null) return widget.profile!;
    return UserProfile(
      name: (widget.userName != null && widget.userName!.trim().isNotEmpty)
          ? widget.userName!.trim()
          : 'Dharshika R',
      email: (widget.userEmail != null && widget.userEmail!.trim().isNotEmpty)
          ? widget.userEmail!.trim()
          : 'dharshika@splitra.app',
      phoneNumber: '+91 98765 43210',
    );
  }

  Future<void> _openPhotoPicker() async {
    final updated = await ProfilePhotoSheet.show(
      context,
      profile: _effectiveProfile,
    );
    if (updated == null || !mounted) return;
    await widget.onUpdateProfile?.call(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.photoUpdatedMessage)),
      );
  }

  Future<void> _openEditProfile() async {
    final updated = await EditProfileSheet.show(
      context,
      profile: _effectiveProfile,
    );
    if (updated == null || !mounted) return;
    await widget.onUpdateProfile?.call(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.profileUpdatedMessage)),
      );
  }

  Future<void> _openChangePassword() async {
    final changed = await ChangePasswordSheet.show(
      context,
      onVerifyCurrentPassword:
          widget.onVerifyCurrentPassword ?? (input) => input.length >= 6,
      onChangePassword: widget.onChangePassword ?? (_) async {},
    );
    if (changed != true || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.passwordUpdatedMessage)),
      );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.logout_rounded,
          color: AppColors.negativeFor(Theme.of(dialogContext).brightness),
        ),
        title: const Text(AppStrings.logoutConfirmTitle),
        content: const Text(AppStrings.logoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancelCta),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor:
                  AppColors.negativeFor(Theme.of(dialogContext).brightness),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.logoutTitle),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.onSignOut?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final paddingH = Responsive.horizontalPadding(context);
    final profile = _effectiveProfile;
    final phoneDisplay = profile.phoneNumber.trim().isNotEmpty
        ? profile.phoneNumber.trim()
        : AppStrings.phoneNotSet;

    return Scaffold(
      appBar: SplitraAppBar(
        title: AppStrings.profileTitle,
        actions: [
          IconButton(
            tooltip: AppStrings.editProfile,
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ProfileAvatar(
                          profile: profile,
                          size: 72,
                          onEditTap: _openPhotoPicker,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                profile.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: [
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 14,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                  const SizedBox(width: AppSpacing.xxs),
                                  Expanded(
                                    child: Text(
                                      phoneDisplay,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: Colors.white
                                            .withValues(alpha: 0.88),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 40),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                            ),
                            onPressed: _openEditProfile,
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text(
                              AppStrings.editProfile,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: AppStrings.personalDetailsTitle,
              actionLabel: 'Edit',
              onAction: _openEditProfile,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.person_outline_rounded,
                    color: AppColors.primarySeed,
                    label: AppStrings.fullNameLabel,
                    value: profile.name,
                  ),
                  const Divider(height: 1, indent: 70),
                  _DetailRow(
                    icon: Icons.email_outlined,
                    color: AppColors.secondary,
                    label: AppStrings.emailLabel,
                    value: profile.email,
                  ),
                  const Divider(height: 1, indent: 70),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    color: AppColors.settled,
                    label: AppStrings.phoneNumberLabel,
                    value: phoneDisplay,
                    isMuted: profile.phoneNumber.trim().isEmpty,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: AppStrings.accountSecurityTitle),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const CategoryIconBadge(
                      icon: Icons.manage_accounts_outlined,
                      color: AppColors.primarySeed,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.editProfile),
                    subtitle: const Text(AppStrings.editProfileSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _openEditProfile,
                  ),
                  const Divider(height: 1, indent: 70),
                  ListTile(
                    leading: const CategoryIconBadge(
                      icon: Icons.photo_camera_outlined,
                      color: AppColors.travel,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.profilePhotoTitle),
                    subtitle: const Text(AppStrings.profilePhotoSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _openPhotoPicker,
                  ),
                  const Divider(height: 1, indent: 70),
                  ListTile(
                    leading: const CategoryIconBadge(
                      icon: Icons.lock_reset_rounded,
                      color: AppColors.accent,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.changePassword),
                    subtitle: const Text(AppStrings.changePasswordSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _openChangePassword,
                  ),
                ],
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
                  ThemeModePreviewGrid(
                    selectedMode: widget.themeMode,
                    onChanged: widget.onThemeModeChanged,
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
                  const Divider(height: 1, indent: 70),
                  ListTile(
                    leading: const CategoryIconBadge(
                      icon: Icons.cloud_outlined,
                      color: AppColors.secondary,
                      size: 38,
                      iconSize: 20,
                    ),
                    title: const Text(AppStrings.cloudSyncLabel),
                    subtitle: Text(
                      widget.cloudStatusLabel ??
                          FirebaseBootstrap.status.shortLabel,
                    ),
                    trailing: Icon(
                      FirebaseBootstrap.status.isReadyForCloud
                          ? Icons.cloud_done_rounded
                          : Icons.cloud_queue_rounded,
                      color: FirebaseBootstrap.status.isReadyForCloud
                          ? AppColors.positiveFor(theme.brightness)
                          : colors.onSurfaceVariant,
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
                    AppStrings.logoutTitle,
                    style: TextStyle(
                      color: AppColors.negativeFor(theme.brightness),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(AppStrings.logoutSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _confirmLogout,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.isMuted = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListTile(
      leading: CategoryIconBadge(
        icon: icon,
        color: color,
        size: 38,
        iconSize: 20,
      ),
      title: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isMuted ? colors.onSurfaceVariant : colors.onSurface,
          fontWeight: isMuted ? FontWeight.w400 : FontWeight.w600,
        ),
      ),
    );
  }
}
