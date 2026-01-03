class DateTimeExtractor {
  static DateTime? extract(String text) {
    final lower = text.toLowerCase();

    final date = _extractDate(lower);
    final time = _extractTime(lower);

    if (date == null || time == null) return null;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  // ---------------- DATE ----------------
  static DateTime? _extractDate(String text) {
    final now = DateTime.now();

    // today / tomorrow
    if (RegExp(r'\btoday\b').hasMatch(text)) {
      return now;
    }

    if (RegExp(r'\btomorrow\b').hasMatch(text)) {
      return now.add(const Duration(days: 1));
    }

    // dd/mm or dd-mm
    final numericDate =
    RegExp(r'\b(\d{1,2})[\/\-](\d{1,2})\b').firstMatch(text);

    if (numericDate != null) {
      final day = int.parse(numericDate.group(1)!);
      final month = int.parse(numericDate.group(2)!);

      return DateTime(now.year, month, day);
    }

    // month names (short + full)
    final monthMap = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };

    for (final entry in monthMap.entries) {
      final match =
      RegExp(r'\b(\d{1,2})\s?' + entry.key + r'\b').firstMatch(text);

      if (match != null) {
        final day = int.parse(match.group(1)!);
        return DateTime(now.year, entry.value, day);
      }
    }

    return null;
  }

  // ---------------- TIME ----------------
  static DateTime? _extractTime(String text) {
    // 5:30 pm / 5:30pm
    final amPmWithMinutes =
    RegExp(r'\b(\d{1,2}):(\d{2})\s?(am|pm)\b').firstMatch(text);

    if (amPmWithMinutes != null) {
      int hour = int.parse(amPmWithMinutes.group(1)!);
      int minute = int.parse(amPmWithMinutes.group(2)!);
      final period = amPmWithMinutes.group(3)!;

      if (period == 'pm' && hour < 12) hour += 12;
      if (period == 'am' && hour == 12) hour = 0;

      return DateTime(0, 0, 0, hour, minute);
    }

    // 5 pm / 5pm
    final amPm =
    RegExp(r'\b(\d{1,2})\s?(am|pm)\b').firstMatch(text);

    if (amPm != null) {
      int hour = int.parse(amPm.group(1)!);
      final period = amPm.group(2)!;

      if (period == 'pm' && hour < 12) hour += 12;
      if (period == 'am' && hour == 12) hour = 0;

      return DateTime(0, 0, 0, hour, 0);
    }

    // 17:30 (24-hour)
    final hhmm =
    RegExp(r'\b(\d{1,2}):(\d{2})\b').firstMatch(text);

    if (hhmm != null) {
      return DateTime(
        0,
        0,
        0,
        int.parse(hhmm.group(1)!),
        int.parse(hhmm.group(2)!),
      );
    }

    return null;
  }
}
