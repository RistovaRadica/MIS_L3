import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._internal();

  static final NotificationService instance = NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Request notification permissions (required on iOS, recommended on Android 13+)
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Configure foreground notification presentation on iOS/macOS
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Setup local notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(
      android: androidInit,
    );

    await _localNotifications.initialize(initializationSettings);

    // Basic FCM listeners (for future use if push messages are configured)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      final android = message.notification?.android;
      if (notification != null && android != null) {
        _showInstantNotification(
          title: notification.title ?? 'Recipe of the day',
          body: notification.body ?? 'Open the app and discover a tasty recipe!',
        );
      }
    });

    _initialized = true;

    // Schedule a daily reminder to open the app and see a random recipe
    await scheduleDailyRecipeReminder();
  }

  Future<void> _showInstantNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'recipe_channel',
      'Recipe Notifications',
      channelDescription: 'Reminders to view a random recipe of the day',
      importance: Importance.max,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      0,
      title,
      body,
      notificationDetails,
    );
  }

  /// Schedules a local notification every day at 8:00 PM device time
  Future<void> scheduleDailyRecipeReminder({TimeOfDay? time}) async {
    final now = TimeOfDay.now();
    final reminderTime = time ?? const TimeOfDay(hour: 20, minute: 0);

    final androidDetails = AndroidNotificationDetails(
      'daily_recipe_channel',
      'Daily Recipe Reminder',
      channelDescription: 'Daily reminder to open the app and see a random recipe',
      importance: Importance.high,
      priority: Priority.high,
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    final nowDateTime = DateTime.now();
    DateTime firstTrigger = DateTime(
      nowDateTime.year,
      nowDateTime.month,
      nowDateTime.day,
      reminderTime.hour,
      reminderTime.minute,
    );

    if (firstTrigger.isBefore(nowDateTime)) {
      firstTrigger = firstTrigger.add(const Duration(days: 1));
    }

    await _localNotifications.zonedSchedule(
      1,
      'Recipe of the day',
      'Open the app and discover today\'s random recipe!',
      tz.TZDateTime.from(firstTrigger.toLocal(), tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}


