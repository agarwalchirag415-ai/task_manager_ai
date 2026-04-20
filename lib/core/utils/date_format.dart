import 'package:intl/intl.dart';

class DateFormatUtils {
  DateFormatUtils._();

  static final _monthDay = DateFormat('MMM d');
  static final _fullDate = DateFormat('EEE, MMM d, y');

  static String relative(DateTime date) {
    final now = DateTime.now();
    final d = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = d.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    if (diff > 1 && diff < 7) return DateFormat('EEEE').format(date);
    return _monthDay.format(date);
  }

  static String full(DateTime date) => _fullDate.format(date);
}
