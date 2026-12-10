import 'package:intl/intl.dart';

class Money {
  static final NumberFormat _f = NumberFormat('#,##0', 'en_US');

  static String format(int value) => _f.format(value);

  static int parse(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9\-]'), '');
    if (cleaned.isEmpty || cleaned == '-') return 0;
    return int.tryParse(cleaned) ?? 0;
  }
}
