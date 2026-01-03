import 'package:intl/intl.dart';

class DateFormatter {
  static String format(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);

    String dayString;
    if (dateOnly == today) {
      dayString = "Today";
    } else if (dateOnly == tomorrow) {
      dayString = "Tomorrow";
    } else {
      dayString = DateFormat('EEE, MMM d').format(dateTime);
    }

    final timeString = DateFormat('h:mm a').format(dateTime);

    return "$dayString at $timeString";
  }
}
