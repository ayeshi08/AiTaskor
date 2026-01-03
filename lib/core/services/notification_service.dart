class NotificationService {
  static Future<void> scheduleNotification(
      String title,
      DateTime dateTime,
      ) async {
    // flutter_local_notifications setup here
    print("Reminder scheduled at $dateTime for $title");
  }
}
