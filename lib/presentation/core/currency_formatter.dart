import 'package:intl/intl.dart';

/// Formats numeric prices in Indian Rupees (₹) using the `intl` package.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _wholeFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _decimalFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String formatInr(double amount) {
    if (amount == amount.roundToDouble()) {
      return _wholeFormat.format(amount);
    }
    return _decimalFormat.format(amount);
  }
}
