/*

These are some helpful functions used across the app

*/

// convert string to a double
import 'package:intl/intl.dart';

double convertStringToDouble(String string) {
  double? amount = double.tryParse(string);
  return amount ?? 0;
}

// format double amount into kenya shillings and cents
String formatAmount(double amount) {
  final formatter = NumberFormat.currency(
    locale: "en_KE",
    symbol: "Ksh ",
    name: "KES",
    decimalDigits: 2,
  );

  return formatter.format(amount);
}

// calculate the number of months since the first start month
int calculateMonthcount(int startYear, startMonth, currentYear, currentMonth) {
  int monthCount =
      (currentYear - startYear) * 12 + currentMonth - startMonth + 1;
  return monthCount;
}
