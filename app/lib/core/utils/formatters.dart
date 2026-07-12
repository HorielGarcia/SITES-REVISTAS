import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  static String currency(num? value) {
    if (value == null) return '—';
    return _currency.format(value);
  }

  static final DateFormat _date = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm', 'pt_BR');
  static final DateFormat _time = DateFormat('HH:mm', 'pt_BR');

  static String date(DateTime? value) {
    if (value == null) return '—';
    return _date.format(value.toLocal());
  }

  static String dateTime(DateTime? value) {
    if (value == null) return '—';
    return _dateTime.format(value.toLocal());
  }

  static String time(DateTime? value) {
    if (value == null) return '—';
    return _time.format(value.toLocal());
  }

  static String relative(DateTime value) {
    final Duration diff = DateTime.now().difference(value);
    if (diff.inSeconds < 60) return 'agora';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min atrás';
    if (diff.inHours < 24) return '${diff.inHours} h atrás';
    if (diff.inDays < 7) return '${diff.inDays} d atrás';
    return date(value);
  }
}
