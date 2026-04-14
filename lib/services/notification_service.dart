import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:io';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  factory NotificationService() => _instance;
  NotificationService._internal();

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminder_channel',
      'Daily Reminders',
      channelDescription: 'Daily reflection reminders from DearMe',
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      enableLights: true,
      playSound: true,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  Future<void> initialize() async {
    if (_isInitialized) return;

    tz.setLocalLocation(tz.getLocation('Asia/Singapore'));

    const channel = AndroidNotificationChannel(
      'reminder_channel',
      'Daily Reminders',
      description: 'Daily reflection reminders from DearMe',
      importance: Importance.max,
      enableVibration: true,
      playSound: true,
    );
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
    );
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (d) =>
          debugPrint('Notification tapped: ${d.payload}'),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await requestNotificationPermission();
    await _requestBatteryOptimizationExemption();
    _isInitialized = true;
    debugPrint('NotificationService initialized');
  }

  Future<bool> requestNotificationPermission() async {
    try {
      final status = await Permission.notification.request();
      if (status.isPermanentlyDenied) openAppSettings();
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  Future<void> _requestBatteryOptimizationExemption() async {
    if (!Platform.isAndroid) return;
    try {
      final status = await Permission.ignoreBatteryOptimizations.status;
      if (!status.isGranted) {
        await Permission.ignoreBatteryOptimizations.request();
      }
    } catch (e) {
      debugPrint('Battery opt error: $e');
    }
  }

  Future<Map<String, bool>> checkPermissions() async {
    return {
      'notification': await Permission.notification.isGranted,
      'batteryExempt': await Permission.ignoreBatteryOptimizations.isGranted,
    };
  }

  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required TimeOfDay timeOfDay,
  }) async {
    await _plugin.cancel(id: id);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_hour', timeOfDay.hour);
    await prefs.setInt('reminder_minute', timeOfDay.minute);
    await prefs.setBool('notifications_enabled', true);

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfTime(timeOfDay),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    final hh = timeOfDay.hour.toString().padLeft(2, '0');
    final mm = timeOfDay.minute.toString().padLeft(2, '0');
    debugPrint('Reminder scheduled daily at $hh:$mm');
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> cancelReminder(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', false);
    await _plugin.cancel(id: id);
    debugPrint('Reminder $id cancelled');
  }

  Future<void> cancelAllReminders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', false);
    await _plugin.cancelAll();
  }

  Future<void> showImmediate({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      if (!await Permission.notification.isGranted) {
        if (!await requestNotificationPermission()) return;
      }
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('Error showing notification: $e');
    }
  }

  Future<void> scheduleAfterDuration({
    required int id,
    required String title,
    required String body,
    required Duration duration,
  }) async {
    await _plugin.cancel(id: id);
    final fireAt = tz.TZDateTime.now(tz.local).add(duration);
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: fireAt,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    debugPrint('One-off notification in ${duration.inSeconds}s');
  }

  Future<List<PendingNotificationRequest>> getPendingReminders() async {
    try {
      return await _plugin.pendingNotificationRequests();
    } catch (e) {
      return [];
    }
  }
}
