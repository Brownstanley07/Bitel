import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get_storage/get_storage.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class DailyDataNotificationService {
  DailyDataNotificationService._();

  static const _notificationId = 20261207;
  static final _storage = GetStorage();
  static final _notifications = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static bool _authListenerStarted = false;

  static void watchSignOut() {
    if (_authListenerStarted) return;
    _authListenerStarted = true;
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) _cancelIfInitialized();
    });
  }

  static String? get _preferenceKey {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid == null ? null : 'daily_data_notification_$uid';
  }

  static bool get enabled {
    final key = _preferenceKey;
    return key != null && (_storage.read<bool>(key) ?? true);
  }

  static bool get pushSoundEnabled => enabled;

  static Future<void> sync() async {
    if (_preferenceKey == null || !enabled) {
      await _cancelIfInitialized();
      return;
    }
    try {
      await _initialize();
      final android = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ios = _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final androidAllowed = await android?.requestNotificationsPermission();
      final iosAllowed = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      if (androidAllowed == false || iosAllowed == false) return;

      tz_data.initializeTimeZones();
      final zone = (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(zone));
      final now = tz.TZDateTime.now(tz.local);
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);
      if (!next.isAfter(now)) {
        next = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, 9);
      }
      await _notifications.cancel(id: _notificationId);
      await _notifications.zonedSchedule(
        id: _notificationId,
        title: 'Bitel daily data check',
        body: 'Open Bitel to check your current data balance and activity.',
        scheduledDate: next,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'bitel_daily_data',
            'Daily data reminders',
            channelDescription:
                'Daily reminder to check your Bitel data balance',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: 'ic_stat_bitel',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error) {
      debugPrint('Daily data notification scheduling failed: $error');
    }
  }

  static Future<void> setEnabled(bool value) async {
    final key = _preferenceKey;
    if (key == null) return;
    await _storage.write(key, value);
    if (value) {
      await sync();
    } else {
      await _cancelIfInitialized();
    }
  }

  static Future<void> _initialize() async {
    if (_initialized) return;
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_bitel'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  static Future<void> _cancelIfInitialized() async {
    try {
      await _initialize();
      await _notifications.cancel(id: _notificationId);
    } catch (error) {
      debugPrint('Daily data notification cancellation failed: $error');
    }
  }
}
