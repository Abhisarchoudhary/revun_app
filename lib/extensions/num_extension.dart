import 'package:intl/intl.dart';

extension CurrencyFormatting on num {
  String toCurrency() {
    return NumberFormat('#,##0.00').format(this);
  }
}
