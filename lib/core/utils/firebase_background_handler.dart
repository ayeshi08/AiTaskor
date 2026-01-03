import 'package:firebase_messaging/firebase_messaging.dart';
import 'notification_helper.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  print('🔵 FCM background message received');

  final title = message.notification?.title ?? 'Reminder';
  final body = message.notification?.body ?? 'You have a task reminder';

  await NotificationHelper.showInstantNotification(
    title: title,
    body: body,
  );
}
