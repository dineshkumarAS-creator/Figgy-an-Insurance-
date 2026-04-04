import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:figgy_app/services/api_service.dart';
import 'package:figgy_app/services/navigation_service.dart';
import 'package:figgy_app/screens/claim_details_screen.dart';
import 'package:figgy_app/features/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final _dataStreamController =
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get dataStream => _dataStreamController.stream;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    if (kIsWeb) {
      debugPrint(
        '[NotificationService] Skipping full FCM initialization on Web for Hackathon demo',
      );
      _initialized = true;
      return;
    }

    // 1. Request permissions
    try {
      _fcm ??= FirebaseMessaging.instance;
      NotificationSettings settings = await _fcm!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('[NotificationService] User granted permission');
      } else {
        debugPrint('[NotificationService] User declined permission');
        _initialized = true;
        return;
      }
    } catch (e) {
      debugPrint('[NotificationService] Permission request failed: $e');
      _initialized = true;
      return;
    }

    // 2. Setup Local Notifications
    const AndroidInitializationSettings initSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(
      android: initSettingsAndroid,
    );
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // This handles taps on local notifications (foreground notifications we showed manually)
        // details.payload could contain screen/id JSON
      },
    );

    // 3. Get FCM Token
    try {
<<<<<<< HEAD
      String? token = await _fcm.getToken();
      await _syncFCMToken(token);
=======
      String? token = await _fcm!.getToken();
      if (token != null) await _syncFCMToken(token);
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
    } catch (e) {
      debugPrint('[NotificationService] Token fetch failed: $e');
    }
    _fcm!.onTokenRefresh.listen(_syncFCMToken);

    // 4. Foreground notifications
    try {
      FirebaseMessaging.onMessage.listen((message) {
        _dataStreamController.add(message.data);
        _showLocalNotification(message);
      });
    } catch (e) {
      debugPrint('[NotificationService] Foreground listener failed: $e');
    }

    // 5. TAP HANDLERS (Deep-linking)

    try {
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _handleNotificationTap(message);
      });
    } catch (e) {
      debugPrint(
        '[NotificationService] Message opened app listener failed: $e',
      );
    }

    try {
      _fcm!.getInitialMessage().then((RemoteMessage? message) {
        if (message != null) {
          _handleNotificationTap(message);
        }
      });
    } catch (e) {
      debugPrint('[NotificationService] Initial message fetch failed: $e');
    }

    _initialized = true;
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('[NotificationService] Tapped with Data: ${message.data}');
    final screen = message.data['screen'];
    final claimId = message.data['claim_id'];

    if (screen == 'claim_details' && claimId != null) {
      NavigationService.navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => ClaimDetailsScreen(claimId: claimId)),
      );
    } else if (screen == 'profile_upi_edit' || screen == 'profile') {
      NavigationService.navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    }
  }

  Future<void> _syncFCMToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', token);
      final workerId = prefs.getString('worker_id');
      if (workerId == null) return;
      await ApiService().updateFcmToken(token);
    } catch (e) {
      debugPrint('[NotificationService] Sync failed: $e');
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    if (notification != null && !kIsWeb) {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'figgy_claim_updates',
            'Claim Updates',
            channelDescription: 'Notifications regarding your GigShield claims',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          );
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(android: androidDetails),
        payload: message.data['screen'],
      );
    } else if (notification != null && kIsWeb) {
      debugPrint(
        '[NotificationService] Web Push: ${notification.title} - ${notification.body}',
      );
    }
  }
}
