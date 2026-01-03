import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> alarmCallback(int id) async {
  final plugin = FlutterLocalNotificationsPlugin();

  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  const settings = InitializationSettings(android: android);

  await plugin.initialize(settings);

  await plugin.show(
    id,
    'Task Reminder',
    'Your scheduled task time has arrived',
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'task_channel_id',
        'Task Reminders',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
  );
}
