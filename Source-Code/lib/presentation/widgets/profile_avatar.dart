import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/user_profile.dart';

/// Maps an [AvatarStyle] to a two-stop gradient palette for [ProfileAvatar].
List<Color> avatarGradientFor(AvatarStyle style) {
  return switch (style) {
    AvatarStyle.initials => const [Color(0xFF475569), Color(0xFF1E293B)],
    AvatarStyle.aurora => const [AppColors.primaryDeep, AppColors.secondary],
    AvatarStyle.ocean => const [Color(0xFF0284C7), Color(0xFF0F766E)],
    AvatarStyle.sunset => const [Color(0xFFF97316), Color(0xFFE11D48)],
    AvatarStyle.forest => const [Color(0xFF059669), Color(0xFF166534)],
    AvatarStyle.berry => const [Color(0xFF7C3AED), Color(0xFFDB2777)],
  };
}

/// Reusable circular profile avatar supporting photo URLs, styled gradients,
/// user initials, and an optional camera edit button badge.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    this.size = 76,
    this.onEditTap,
    this.borderColor,
    this.borderWidth = 2.5,
  });

  final UserProfile profile;
  final double size;
  final VoidCallback? onEditTap;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final gradient = avatarGradientFor(profile.avatarStyle);
    final effectiveBorder = borderColor ?? Colors.white.withValues(alpha: 0.45);
    final innerSize = size - borderWidth * 2;

    Widget fallback() {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Text(
            profile.initials,
            style: TextStyle(
              color: Colors.white,
              fontSize: innerSize * 0.36,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
      );
    }

    final avatarCore = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: effectiveBorder, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: profile.hasPhotoUrl
            ? Image.network(
                profile.photoUrl!.trim(),
                width: innerSize,
                height: innerSize,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return fallback();
                },
              )
            : fallback(),
      ),
    );

    if (onEditTap == null) return avatarCore;

    final badgeSize = (size * 0.34).clamp(24.0, 32.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(onTap: onEditTap, child: avatarCore),
        Positioned(
          right: -2,
          bottom: -2,
          child: Material(
            color: colors.surface,
            shape: CircleBorder(
              side: BorderSide(color: colors.outlineVariant, width: 1),
            ),
            elevation: 2,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEditTap,
              child: Tooltip(
                message: 'Change profile photo',
                child: SizedBox(
                  width: badgeSize,
                  height: badgeSize,
                  child: Icon(
                    Icons.photo_camera_rounded,
                    size: badgeSize * 0.56,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
