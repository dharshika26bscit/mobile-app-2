import 'package:flutter_test/flutter_test.dart';
import 'package:splitra/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats positive and zero amounts with default rupee symbol', () {
      expect(CurrencyFormatter.format(0), '₹0.00');
      expect(CurrencyFormatter.format(125.5), '₹125.50');
    });

    test('formats negative amounts with leading minus sign', () {
      expect(CurrencyFormatter.format(-42.75), '-₹42.75');
    });

    test('supports custom currency symbols and decimal precision', () {
      expect(
        CurrencyFormatter.format(99.9, symbol: r'$', decimals: 0),
        r'$100',
      );
    });
  });
}
