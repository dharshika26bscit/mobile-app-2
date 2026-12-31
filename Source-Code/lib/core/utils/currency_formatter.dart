import '../constants/app_constants.dart';

/// Lightweight currency formatting utility with zero external dependencies.
abstract final class CurrencyFormatter {
  static String format(
    double amount, {
    String symbol = AppConstants.defaultCurrencySymbol,
    int decimals = 2,
  }) {
    final zero = 0.0.toStringAsFixed(decimals);
    if (amount.isNaN || amount.isInfinite) {
      return '$symbol$zero';
    }
    final formatted = amount.abs().toStringAsFixed(decimals);
    final isNegative = amount < 0 && formatted != zero;
    return isNegative ? '-$symbol$formatted' : '$symbol$formatted';
  }
}
