import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings();

    const settings = InitializationSettings(android: android, iOS: iOS);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        print('🔔 Notification tapped: ${response.payload}');
      },
    );

    // 🔔 ANDROID 13+ permission
    await Permission.notification.request();

    // 📢 Create notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'task_channel_id',
      'Task Reminders',
      description: 'Reminders for scheduled tasks',
      importance: Importance.max,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) return;

    // << ADD THIS BLOCK AT THE TOP >>
    print('🟢 Scheduling notification');
    print('   ID: $id');
    print('   Title: $title');
    print('   Scheduled at: $scheduledDate');
    print('   Now: ${DateTime.now()}');

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_channel_id',
            'Task Reminders',
            channelDescription: 'Reminders for scheduled tasks',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      print('✅ Notification scheduled successfully'); // << ADD THIS >>
    } catch (e) {
      print('❌ Failed to schedule notification: $e'); // << ADD THIS >>
    }
  }

  static Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_channel_id',
            'Task Reminders',
            channelDescription: 'Reminders for scheduled tasks',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
      print('✅ Instant notification shown');
    } catch (e) {
      print('❌ Failed to show instant notification: $e');
    }
  }

  static Future<void> saveTaskToFirestore({
    required String title,
    required String description,
    required DateTime remindAt,
    required String fcmToken,
  }) async {
    try {
      final docRef =
      FirebaseFirestore.instance.collection('tasks').doc();

      await docRef.set({
        'title': title,
        'description': description,
        'remindAt': Timestamp.fromDate(remindAt), // ✅ CORRECT PLACE
        'fcmToken': fcmToken,
        'notified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('✅ Task saved to Firestore: ${docRef.id}');
    } catch (e) {
      print('❌ Failed to save task to Firestore: $e');
    }
  }


}
