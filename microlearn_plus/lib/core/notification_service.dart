import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    final granted = await androidImplementation
        ?.requestNotificationsPermission();

    return granted ?? false;
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      1001,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'microlearn_general_channel',
          'MicroLearn General',
          channelDescription: 'Notificaciones generales de MicroLearn+',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> enableDailyReminder() async {
    await _plugin.periodicallyShow(
      2001,
      'MicroLearn+',
      'Tienes micro-lecciones pendientes para hoy 📚',
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'microlearn_daily_channel',
          'MicroLearn Daily Reminder',
          channelDescription: 'Recordatorios diarios de aprendizaje',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelDailyReminder() async {
    await _plugin.cancel(2001);
  }
}
