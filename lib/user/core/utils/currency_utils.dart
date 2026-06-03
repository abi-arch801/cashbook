import 'package:intl/intl.dart';

class CurrencyUtils {
  static final _full = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  static String formatIDR(double amount, {bool compact = false}) {
    if (!compact) return _full.format(amount);
    if (amount >= 1000000000) return 'Rp ${(amount / 1000000000).toStringAsFixed(1)}M';
    if (amount >= 1000000) return 'Rp ${(amount / 1000000).toStringAsFixed(1)}Jt';
    if (amount >= 1000) return 'Rp ${(amount / 1000).toStringAsFixed(0)}Rb';
    return _full.format(amount);
  }
}
