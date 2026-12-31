import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';

/// Custom layered card illustration for "Manage shared expenses".
class SharedExpensesIllustration extends StatelessWidget {
  const SharedExpensesIllustration({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _IllustrationBackdrop(
            size: size,
            color: AppColors.primarySeed,
          ),
          // Tilted background bill card for depth.
          Transform.rotate(
            angle: -0.1,
            child: Container(
              width: size * 0.56,
              height: size * 0.62,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              ),
            ),
          ),
          // Foreground expense receipt card.
          Container(
            width: size * 0.72,
            padding: EdgeInsets.all(size * 0.055),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: colors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDeep.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(size * 0.025),
                      decoration: BoxDecoration(
                        color: AppColors.primarySeed.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        size: size * 0.075,
                        color: AppColors.primarySeed,
                      ),
                    ),
                    SizedBox(width: size * 0.03),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SkeletonBar(
                            width: size * 0.24,
                            height: 7,
                            color: colors.onSurface.withValues(alpha: 0.8),
                          ),
                          const SizedBox(height: 5),
                          _SkeletonBar(
                            width: size * 0.16,
                            height: 5,
                            color: colors.outlineVariant,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size * 0.06),
                const _ExpenseRowPreview(
                  color: AppColors.food,
                  amount: '₹840',
                ),
                SizedBox(height: size * 0.035),
                const _ExpenseRowPreview(
                  color: AppColors.travel,
                  amount: '₹620',
                ),
                SizedBox(height: size * 0.035),
                const _ExpenseRowPreview(
                  color: AppColors.home,
                  amount: '₹940',
                ),
                SizedBox(height: size * 0.055),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: size * 0.04,
                    vertical: size * 0.025,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySeed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Total',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: size * 0.042,
                            fontWeight: FontWeight.w600,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '₹2,400',
                            style: TextStyle(
                              fontSize: size * 0.048,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primarySeed,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Overlapping member avatar stack badge.
          Positioned(
            right: size * 0.05,
            top: size * 0.11,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: colors.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MiniAvatar(letter: 'D', color: AppColors.primarySeed),
                  SizedBox(width: 4),
                  _MiniAvatar(letter: 'A', color: AppColors.food),
                  SizedBox(width: 4),
                  _MiniAvatar(letter: 'R', color: AppColors.travel),
                ],
              ),
            ),
          ),
          // Floating split check pill.
          Positioned(
            left: size * 0.04,
            bottom: size * 0.11,
            child: _FloatingIconPill(
              icon: Icons.call_split_rounded,
              label: 'Split 3 ways',
              color: AppColors.accent,
              surface: surface,
              borderColor: colors.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom donut-chart contribution illustration for "Track contributions".
class TrackContributionsIllustration extends StatelessWidget {
  const TrackContributionsIllustration({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _IllustrationBackdrop(
            size: size,
            color: AppColors.travel,
          ),
          // Central donut chart card.
          Container(
            width: size * 0.6,
            height: size * 0.6,
            decoration: BoxDecoration(
              color: surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: AppColors.travel.withValues(alpha: 0.16),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: CustomPaint(
              painter: _ContributionDonutPainter(
                trackColor: colors.outlineVariant.withValues(alpha: 0.35),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.pie_chart_rounded,
                      size: size * 0.11,
                      color: AppColors.travel,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '100%',
                      style: TextStyle(
                        fontSize: size * 0.06,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Top-left contribution pill.
          Positioned(
            left: size * 0.02,
            top: size * 0.14,
            child: _FloatingIconPill(
              icon: Icons.trending_up_rounded,
              label: 'You paid 55%',
              color: AppColors.positiveFor(theme.brightness),
              surface: surface,
              borderColor: colors.outlineVariant,
            ),
          ),
          // Bottom-right contribution pill.
          Positioned(
            right: size * 0.02,
            bottom: size * 0.13,
            child: _FloatingIconPill(
              icon: Icons.balance_rounded,
              label: 'Fair shares',
              color: AppColors.primarySeed,
              surface: surface,
              borderColor: colors.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom real-time notification stack illustration for "Get instant updates".
class InstantUpdatesIllustration extends StatelessWidget {
  const InstantUpdatesIllustration({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _IllustrationBackdrop(
            size: size,
            color: AppColors.settled,
          ),
          // Subtle back notification card.
          Positioned(
            top: size * 0.2,
            child: Container(
              width: size * 0.56,
              height: size * 0.24,
              decoration: BoxDecoration(
                color: surface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
          // Primary notification card.
          Positioned(
            top: size * 0.27,
            child: Container(
              width: size * 0.84,
              padding: EdgeInsets.all(size * 0.05),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(color: colors.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.settled.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(size * 0.032),
                    decoration: BoxDecoration(
                      color: AppColors.settled.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: size * 0.09,
                      color: AppColors.settled,
                    ),
                  ),
                  SizedBox(width: size * 0.04),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Expense settled',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: size * 0.048,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'now',
                              style: TextStyle(
                                fontSize: size * 0.038,
                                color: AppColors.settled,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _SkeletonBar(
                          width: size * 0.34,
                          height: 6,
                          color: colors.outlineVariant,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floating bell icon badge with amber alert dot.
          Positioned(
            right: size * 0.07,
            top: size * 0.09,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: EdgeInsets.all(size * 0.045),
                  decoration: BoxDecoration(
                    color: AppColors.settled,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.settled.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    size: size * 0.09,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bottom live sync pill.
          Positioned(
            left: size * 0.08,
            bottom: size * 0.14,
            child: _FloatingIconPill(
              icon: Icons.bolt_rounded,
              label: 'Instant sync',
              color: AppColors.accent,
              surface: surface,
              borderColor: colors.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustrationBackdrop extends StatelessWidget {
  const _IllustrationBackdrop({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 0.9,
      height: size * 0.9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.2),
            color.withValues(alpha: 0.06),
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.25, 0.72, 1.0],
        ),
      ),
    );
  }
}

class _ExpenseRowPreview extends StatelessWidget {
  const _ExpenseRowPreview({required this.color, required this.amount});

  final Color color;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SkeletonBar(
            width: double.infinity,
            height: 6,
            color: colors.outlineVariant,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          amount,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({required this.letter, required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 10,
      backgroundColor: color,
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _FloatingIconPill extends StatelessWidget {
  const _FloatingIconPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.surface,
    required this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color surface;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContributionDonutPainter extends CustomPainter {
  const _ContributionDonutPainter({required this.trackColor});

  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 11.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth * 1.1);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, trackPaint);

    void drawSegment(double start, double sweep, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(arcRect, start, sweep, false, paint);
    }

    drawSegment(-math.pi / 2, math.pi * 0.95, AppColors.primarySeed);
    drawSegment(math.pi * 0.56, math.pi * 0.58, AppColors.travel);
    drawSegment(math.pi * 1.25, math.pi * 0.2, AppColors.accent);
  }

  @override
  bool shouldRepaint(covariant _ContributionDonutPainter oldDelegate) =>
      oldDelegate.trackColor != trackColor;
}
