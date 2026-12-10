import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _currencyFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'ETB ',
    decimalDigits: 0,
  );

  static String currency(double amount) => _currencyFormat.format(amount);

  static String shortDate(DateTime date) =>
      DateFormat('MMM d, yyyy').format(date);

  static String fullDateTime(DateTime date) =>
      DateFormat('MMM d, yyyy • h:mm a').format(date);

  static String monthDay(DateTime date) => DateFormat('MMM d').format(date);
}
