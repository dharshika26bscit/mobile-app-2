import 'package:material_ui/material_ui.dart';

/// Brand, surface, and semantic color tokens for Splitra.
abstract final class AppColors {
  // Primary emerald-teal palette with warm amber accent.
  static const Color primarySeed = Color(0xFF0B6E69);
  static const Color primaryDeep = Color(0xFF084C4A);
  static const Color secondary = Color(0xFF14B8A6);
  static const Color accent = Color(0xFFF59E0B);

  // Surface tiers — Light
  static const Color lightBackground = Color(0xFFF2F6F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFE7F0EE);
  static const Color lightBorder = Color(0xFFDCE7E4);

  // Surface tiers — Dark
  static const Color darkBackground = Color(0xFF0B1414);
  static const Color darkSurface = Color(0xFF121F1F);
  static const Color darkSurfaceMuted = Color(0xFF1A2B2B);
  static const Color darkBorder = Color(0xFF243A3A);

  // Semantic statuses
  static const Color positive = Color(0xFF15803D);
  static const Color positiveDark = Color(0xFF4ADE80);
  static const Color negative = Color(0xFFDC2626);
  static const Color negativeDark = Color(0xFFF87171);
  static const Color neutral = Color(0xFF64748B);

  // Category badge tints
  static const Color travel = Color(0xFF2563EB);
  static const Color food = Color(0xFFEA580C);
  static const Color home = Color(0xFF7C3AED);
  static const Color utilities = Color(0xFF0891B2);
  static const Color settled = Color(0xFF16A34A);

  /// Returns a theme-aware positive balance color.
  static Color positiveFor(Brightness brightness) =>
      brightness == Brightness.dark ? positiveDark : positive;

  /// Returns a theme-aware negative balance color.
  static Color negativeFor(Brightness brightness) =>
      brightness == Brightness.dark ? negativeDark : negative;
}
