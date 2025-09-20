import 'package:intl/intl.dart';

class CurrencyFormatter {
  // Format currency amount based on currency code
  static String formatAmount(double amount, String currencyCode) {
    try {
      switch (currencyCode) {
        case 'USD':
          return NumberFormat.currency(
            symbol: '\$',
            decimalDigits: 2,
          ).format(amount);
        case 'MMK':
          return NumberFormat.currency(
            symbol: 'K ',
            decimalDigits: 0,
          ).format(amount);
        case 'SGD':
          return NumberFormat.currency(
            symbol: 'S\$',
            decimalDigits: 2,
          ).format(amount);
        case 'THB':
          return NumberFormat.currency(
            symbol: '฿',
            decimalDigits: 2,
          ).format(amount);
        case 'VND':
          return NumberFormat.currency(
            symbol: '₫',
            decimalDigits: 0,
          ).format(amount);
        case 'MYR':
          return NumberFormat.currency(
            symbol: 'RM',
            decimalDigits: 2,
          ).format(amount);
        case 'IDR':
          return NumberFormat.currency(
            symbol: 'Rp',
            decimalDigits: 0,
          ).format(amount);
        default:
          return NumberFormat.currency(
            symbol: '$currencyCode ',
            decimalDigits: 2,
          ).format(amount);
      }
    } catch (e) {
      // Fallback formatting
      return '$currencyCode ${amount.toStringAsFixed(2)}';
    }
  }

  // Get currency symbol only
  static String getCurrencySymbol(String currencyCode) {
    switch (currencyCode) {
      case 'USD':
        return '\$';
      case 'MMK':
        return 'K';
      case 'SGD':
        return 'S\$';
      case 'THB':
        return '฿';
      case 'VND':
        return '₫';
      case 'MYR':
        return 'RM';
      case 'IDR':
        return 'Rp';
      default:
        return currencyCode;
    }
  }

  // Format amount with just symbol (shorter version)
  static String formatCompact(double amount, String currencyCode) {
    final symbol = getCurrencySymbol(currencyCode);

    // For currencies that typically don't use decimals
    if (['MMK', 'VND', 'IDR'].contains(currencyCode)) {
      return '$symbol${amount.toStringAsFixed(0)}';
    }

    return '$symbol${amount.toStringAsFixed(2)}';
  }
}
