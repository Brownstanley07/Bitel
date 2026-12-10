import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../endpoint/api_endpoint.dart';

class FreeDataBonusService {
  FreeDataBonusService._();

  static final _notifications = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<int> remainingMegabytes() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null)
      throw StateError('Sign in to check your free data bonus.');
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/firebase/user/free-data/eligibility'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${await user.getIdToken()}'
      },
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw StateError('Could not check your free data bonus. Try again.');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return int.tryParse('${data['remaining_mb'] ?? 0}') ?? 0;
  }

  static Future<({String reference, String status})> redeem({
    required String planId,
    required String network,
    required String phone,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to redeem data.');
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/firebase/user/free-data/redeem'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${await user.getIdToken()}'
          },
          body: jsonEncode(
              {'plan_id': planId, 'network': network, 'phone': phone}),
        )
        .timeout(const Duration(seconds: 40));
    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data is! Map) {
      throw StateError(data is Map
          ? data['message']?.toString() ?? 'Could not redeem data.'
          : 'Could not redeem data.');
    }
    return (
      reference: data['reference'].toString(),
      status: data['status'].toString()
    );
  }

  static Future<String> redemptionStatus(String reference) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to check redemption.');
    final response = await http.get(
      Uri.parse(
          '${ApiConfig.baseUrl}/firebase/user/free-data/redeem/${Uri.encodeComponent(reference)}'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${await user.getIdToken()}'
      },
    ).timeout(const Duration(seconds: 22));
    if (response.statusCode != 200)
      throw StateError('Could not check redemption.');
    return (jsonDecode(response.body) as Map<String, dynamic>)['status']
        .toString();
  }

  static Future<void> notifyNotEligible() async {
    const title = 'No free data bonus available';
    const body = 'You are not eligible for a free data bonus at the moment.';
    try {
      if (!_ready) {
        await _notifications.initialize(
            settings: const InitializationSettings(
                android: AndroidInitializationSettings('ic_stat_bitel'),
                iOS: DarwinInitializationSettings()));
        _ready = true;
      }
      final android = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ios = _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final androidAllowed = await android?.requestNotificationsPermission();
      final iosAllowed =
          await ios?.requestPermissions(alert: true, badge: true, sound: true);
      if (androidAllowed == false || iosAllowed == false) {
        Get.snackbar(title, body);
        return;
      }
      await _notifications.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
                'bitel_free_data', 'Free data bonus',
                channelDescription: 'Free data bonus eligibility updates',
                importance: Importance.high,
                priority: Priority.high,
                icon: 'ic_stat_bitel'),
            iOS: DarwinNotificationDetails(
                presentAlert: true, presentSound: true)),
      );
    } catch (error) {
      debugPrint('Free data notification failed: $error');
      Get.snackbar(title, body);
    }
  }
}
