import 'package:intl/intl.dart';

class PriceFormatter {
  static final NumberFormat _priceFormat = NumberFormat('#,##0.00', 'th_TH');

  static String format(dynamic price) {
    if (price is String) {
      return _priceFormat.format(double.parse(price));
    } else if (price is num) {
      return _priceFormat.format(price);
    }
    throw ArgumentError('Invalid price format. Expected String or num.');
  }

  static double parse(String formattedPrice) {
    return _priceFormat.parse(formattedPrice).toDouble();
  }
}
