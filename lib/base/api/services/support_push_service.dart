import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../routes/routes.dart';
import '../../../base/utils/preview_activity.dart';
import '../../../base/utils/notification_store.dart';
import '../endpoint/api_endpoint.dart';
import 'daily_data_notification_service.dart';

class SupportPushService {
  SupportPushService._();

  static bool _initialized = false;
  static bool _permissionRequested = false;
  static bool _permissionGranted = false;
  static int _apnsRetries = 0;

  static String? _token;
  static bool _chatOpen = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user == null) {
        _token = null;
        return;
      }
      if (_permissionGranted) await _refreshToken();
    });

    // ignore: deprecated_member_use
    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      _token = token;
      if (FirebaseAuth.instance.currentUser != null && _permissionGranted)
        await _register(token);
    });
    FirebaseMessaging.onMessage.listen((message) {
      if (PreviewActivity.enabled && message.data['type'] == 'bitel_preview') {
        Get.snackbar(message.notification?.title ?? 'Bitel preview',
            message.notification?.body ?? 'Your test notification arrived.');
        return;
      }
      final title = message.notification?.title ??
          message.data['title'] ?? 'Stay connected, bestie';
      final body = message.notification?.body ?? message.data['body'] ??
          'Bitel Support has replied. Tap to continue your conversation.';
      if (message.data['type'] == 'support_reply') {
        NotificationStore.addNotification(
          title: title,
          message: body,
          type: 'support_reply',
        );
      }
      if (message.data['type'] == 'support_reply' && !_chatOpen) {
        // iOS presents the notification through APNs while the app is open.
        // Android foreground messages use this in-app banner.
        if (defaultTargetPlatform == TargetPlatform.android &&
            DailyDataNotificationService.pushSoundEnabled) {
          Get.snackbar(title, body);
        }
      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen(_openMessage);
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      Future<void>.delayed(
          const Duration(milliseconds: 500), () => _openMessage(initial));
    }
  }

  /// Called after the signed-in home screen is visible, so the OS prompt has context.
  static Future<void> requestNotificationPermission() async {
    if (_permissionRequested || FirebaseAuth.instance.currentUser == null)
      return;
    _permissionRequested = true;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
          alert: true, badge: true, sound: true, provisional: false);
      _permissionGranted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await messaging.setForegroundNotificationPresentationOptions(
            alert: true, badge: true,
            sound: DailyDataNotificationService.pushSoundEnabled);
      }
      if (_permissionGranted) await _refreshToken();
    } catch (error) {
      _permissionRequested = false;
      debugPrint('Notification permission request failed: $error');
    }
  }

  static Future<void> _refreshToken() async {
    if (!_permissionGranted) return;
    try {
      final messaging = FirebaseMessaging.instance;
      if (defaultTargetPlatform == TargetPlatform.iOS &&
          await messaging.getAPNSToken() == null) {
        // APNs registration may complete after the first home frame.
        if (_apnsRetries++ < 5) {
          Future<void>.delayed(const Duration(seconds: 3), _refreshToken);
        }
        return;
      }
      _apnsRetries = 0;
      // The deployed Admin SDK multicast endpoint still addresses FCM tokens.
      // ignore: deprecated_member_use
      _token = await messaging.getToken();
      if (_token != null) await _register(_token!);
    } catch (error) {
      debugPrint('Support push registration pending: $error');
    }
  }

  static void _openMessage(RemoteMessage message) {
    if (message.data['type'] == 'support_reply') {
      Get.toNamed(Routes.tawkChatScreen);
    } else if (message.data['type'] == 'general') {
      Get.toNamed(Routes.notificationScreen);
    } else if (PreviewActivity.enabled &&
        message.data['type'] == 'bitel_preview') {
      Get.toNamed(Routes.notificationScreen);
    }
  }

  static Future<void> _register(String token) async {
    try {
      final identity = FirebaseAuth.instance.currentUser;
      if (identity == null) return;
      final response = await http
          .post(Uri.parse('${ApiConfig.baseUrl}/firebase/user/support/device'),
              headers: {
                'Authorization': 'Bearer ${await identity.getIdToken()}',
                'Content-Type': 'application/json',
                'Accept': 'application/json'
              },
              body: jsonEncode({'token': token}))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw StateError(
            'Device registration failed (${response.statusCode}).');
      }
    } catch (error) {
      debugPrint('Support push token registration failed: $error');
    }
  }

  static Future<void> unregisterCurrentDevice() async {
    final token = _token;
    if (token == null || FirebaseAuth.instance.currentUser == null) return;
    final identity = FirebaseAuth.instance.currentUser!;
    await http
        .delete(Uri.parse('${ApiConfig.baseUrl}/firebase/user/support/device'),
            headers: {
              'Authorization': 'Bearer ${await identity.getIdToken()}',
              'Content-Type': 'application/json',
              'Accept': 'application/json'
            },
            body: jsonEncode({'token': token}))
        .timeout(const Duration(seconds: 15));
    _chatOpen = false;
  }

  static Future<Map<String, dynamic>> identity() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to contact support.');
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/firebase/user/support/identity'),
      headers: {
        'Authorization': 'Bearer ${await user.getIdToken()}',
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('Support identity unavailable (${response.statusCode}).');
    }
    final result = jsonDecode(response.body);
    if (result is! Map<String, dynamic> ||
        result['userId'] is! String ||
        result['hash'] is! String) {
      throw const FormatException('Invalid support identity response.');
    }
    return result;
  }

  static void setChatOpen(bool open) {
    _chatOpen = open;
  }
}
