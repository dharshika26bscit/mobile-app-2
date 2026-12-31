import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';

/// Breakpoint utilities for adapting Splitra across phone and tablet screens.
abstract final class Responsive {
  static const double compactBreakpoint = 380;
  static const double railBreakpoint = 720;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compactBreakpoint;

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= railBreakpoint;

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < compactBreakpoint) return AppSpacing.md;
    if (width < 600) return AppSpacing.lg;
    return AppSpacing.xxl;
  }

  static int gridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 600) return 2;
    return 1;
  }

  static int quickActionColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < compactBreakpoint) return 2;
    return 4;
  }
}

/// Centers content on wide screens while keeping phones edge-to-edge with padding.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
