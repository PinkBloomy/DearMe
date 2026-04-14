import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PushNotificationService {
  static final PushNotificationService _instance =
      PushNotificationService._internal();

  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'reminder_channel',
    'Daily Reminders',
    description: 'Daily reflection reminders',
    importance: Importance.max,
  );

  Future<void> initialize() async {
    debugPrint('[FCM] initialize() called');

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
      macOS: iosInit,
    );

    await _localNotifications.initialize(settings: initSettings);
    debugPrint('[FCM] local notifications initialized');

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    debugPrint('[FCM] notification channel created');

    await _requestPermission();

    debugPrint('[FCM] setting up authStateChanges listener...');
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      debugPrint(
        '[FCM] authStateChanges fired — user: ${user?.uid ?? 'null (not logged in)'}',
      );
      if (user != null) {
        await _registerToken();
      }
    });

    _listenForegroundMessages();
    _listenTokenRefresh();
    debugPrint('[FCM] initialize() complete');
  }

  Future<void> _requestPermission() async {
    final result = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint(
      '[FCM] permission authorizationStatus: ${result.authorizationStatus}',
    );
  }

  Future<void> _registerToken() async {
    debugPrint('[FCM] _registerToken() called');

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('[FCM] ❌ currentUser is null — skipping token save');
      return;
    }
    debugPrint('[FCM] currentUser uid: ${user.uid}');

    try {
      debugPrint('[FCM] calling getToken()...');
      final token = await _messaging.getToken();

      if (token == null) {
        debugPrint('[FCM] ❌ getToken() returned null');
        debugPrint('[FCM]    → Check: google-services.json is correct?');
        debugPrint('[FCM]    → Check: internet connection on device?');
        debugPrint(
          '[FCM]    → Check: Firebase Cloud Messaging API enabled in console?',
        );
        return;
      }

      debugPrint('[FCM] ════════════════════════════════════════════');
      debugPrint('[FCM] 🔔 FCM TOKEN — copy this for testing:');
      debugPrint('[FCM] $token');
      debugPrint('[FCM] ════════════════════════════════════════════');

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('[FCM] ✅ Token saved to Firestore');
    } catch (e, stack) {
      debugPrint('[FCM] ❌ Error in _registerToken: $e');
      debugPrint('[FCM] $stack');
    }
  }

  void _listenTokenRefresh() {
    _messaging.onTokenRefresh.listen((token) async {
      debugPrint('[FCM] 🔄 Token refreshed');
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  void _listenForegroundMessages() {
    debugPrint('[FCM] listening for foreground messages...');
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('[FCM] 📨 Foreground message received: ${message.messageId}');

      final notification = message.notification;
      if (notification == null) {
        debugPrint(
          '[FCM] message has no notification field (data-only message)',
        );
        return;
      }

      await _localNotifications.show(
        id: notification.hashCode,
        title: notification.title ?? 'DearMe',
        body: notification.body ?? '',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminder_channel',
            'Daily Reminders',
            channelDescription: 'Daily reflection reminders',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
      debugPrint('[FCM] ✅ Foreground notification shown');
    });
  }
}
