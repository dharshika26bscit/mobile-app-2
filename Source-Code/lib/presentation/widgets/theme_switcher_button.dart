import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';

/// Compact animated toggle button that switches between light and dark mode.
class ThemeSwitcherButton extends StatelessWidget {
  const ThemeSwitcherButton({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.compact = false,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool compact;

  bool _isDark(BuildContext context) {
    return switch (themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => Theme.of(context).brightness == Brightness.dark,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    final tooltip =
        isDark ? AppStrings.switchToLightMode : AppStrings.switchToDarkMode;

    return IconButton.filledTonal(
      tooltip: tooltip,
      constraints:
          compact ? const BoxConstraints.tightFor(width: 40, height: 40) : null,
      padding: compact ? EdgeInsets.zero : null,
      onPressed: () {
        onThemeModeChanged(isDark ? ThemeMode.light : ThemeMode.dark);
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey<bool>(isDark),
          size: compact ? 20 : 22,
        ),
      ),
    );
  }
}

/// Side-by-side interactive preview tiles for Auto, Light, and Dark modes.
class ThemeModePreviewGrid extends StatelessWidget {
  const ThemeModePreviewGrid({
    super.key,
    required this.selectedMode,
    required this.onChanged,
  });

  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ThemePreviewTile(
            label: AppStrings.themeSystem,
            icon: Icons.brightness_auto_rounded,
            selected: selectedMode == ThemeMode.system,
            isSplitPreview: true,
            isDarkPreview: false,
            onTap: () => onChanged(ThemeMode.system),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ThemePreviewTile(
            label: AppStrings.themeLight,
            icon: Icons.light_mode_rounded,
            selected: selectedMode == ThemeMode.light,
            isSplitPreview: false,
            isDarkPreview: false,
            onTap: () => onChanged(ThemeMode.light),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ThemePreviewTile(
            label: AppStrings.themeDark,
            icon: Icons.dark_mode_rounded,
            selected: selectedMode == ThemeMode.dark,
            isSplitPreview: false,
            isDarkPreview: true,
            onTap: () => onChanged(ThemeMode.dark),
          ),
        ),
      ],
    );
  }
}

class _ThemePreviewTile extends StatelessWidget {
  const _ThemePreviewTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isSplitPreview,
    required this.isDarkPreview,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool isSplitPreview;
  final bool isDarkPreview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final borderColor = selected ? colors.primary : colors.outlineVariant;

    return Semantics(
      selected: selected,
      button: true,
      label: '$label theme preview',
      child: Material(
        color: selected
            ? colors.primaryContainer.withValues(alpha: 0.45)
            : colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: borderColor,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: SizedBox(
                    height: 36,
                    width: double.infinity,
                    child: isSplitPreview
                        ? const Row(
                            children: [
                              Expanded(
                                child: _MiniMockCanvas(isDark: false),
                              ),
                              Expanded(
                                child: _MiniMockCanvas(isDark: true),
                              ),
                            ],
                          )
                        : _MiniMockCanvas(isDark: isDarkPreview),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 13,
                      color:
                          selected ? colors.primary : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? colors.primary : colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMockCanvas extends StatelessWidget {
  const _MiniMockCanvas({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final card = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final accent = isDark ? AppColors.secondary : AppColors.primarySeed;

    return ColoredBox(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 7,
              width: 20,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: 11,
              width: double.infinity,
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
