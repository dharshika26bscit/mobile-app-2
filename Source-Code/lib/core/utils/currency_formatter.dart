import '../constants/app_constants.dart';

/// Lightweight currency formatting utility with zero external dependencies.
abstract final class CurrencyFormatter {
  static String format(
    double amount, {
    String symbol = AppConstants.defaultCurrencySymbol,
    int decimals = 2,
  }) {
    final isNegative = amount < 0;
    final formatted = amount.abs().toStringAsFixed(decimals);
    return isNegative ? '-$symbol$formatted' : '$symbol$formatted';
  }
}
