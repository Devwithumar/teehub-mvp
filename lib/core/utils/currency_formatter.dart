import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _naira = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '\u20A6',
    decimalDigits: 0,
  );

  static String naira(num amount) => _naira.format(amount);
}
