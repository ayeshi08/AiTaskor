import 'package:dart_openai/dart_openai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'core/theme/app_theme.dart';
import 'core/utils/notification_helper.dart';
import 'features/splash/presentation/screen/splash_page.dart';
import 'features/tasks/domain/models/task.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print('🔵 FCM background message received');

  final title = message.notification?.title ?? 'Reminder';
  final body = message.notification?.body ?? 'You have a task reminder';

  await NotificationHelper.showInstantNotification(
    title: title,
    body: body,
  );

}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Firebase
  await Firebase.initializeApp();

  // 🔥 Background FCM handler (MUST be before runApp)
  FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );


  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // 🔥🔥🔥 THIS IS WHERE TOKEN MUST BE
  String? token = await messaging.getToken();
  print('🔥🔥🔥 FCM TOKEN: $token');

  // ⏰ Timezone
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

  // 🔔 Local notifications
  await NotificationHelper.init();

  // 🗄️ Isar DB
  final dir = await getApplicationDocumentsDirectory();
  await Isar.open(
    [TaskSchema],
    directory: dir.path,
  );

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "GenTasker AI",
      // theme: ThemeData(
      //
      //   //colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      // ),

      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,      // Light theme
      darkTheme: AppTheme.darkTheme,   // Dark theme
      themeMode: ThemeMode.dark,
      home:  SplashPage(),
    );
  }
}

