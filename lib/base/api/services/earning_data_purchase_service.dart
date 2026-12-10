import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../endpoint/api_endpoint.dart';

class EarningDataPurchaseService {
  EarningDataPurchaseService._();

  static final _storage = GetStorage();
  static const _uuid = Uuid();

  static String _key(String planId, String phone) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in before buying data.');
    return 'data_purchase_${uid}_${planId}_$phone';
  }

  static bool hasPendingRequest(String planId, String phone) =>
      _storage.read<String>(_key(planId, phone)) != null;

  static Future<Map<String, String>> _headers() async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null || token.isEmpty) {
      throw StateError('Your session has expired. Sign in again.');
    }
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<({String reference, String status})> purchase({
    required String planId,
    required String phone,
    required String expectedPrice,
  }) async {
    final key = _key(planId, phone);
    final requestId = _storage.read<String>(key) ?? _uuid.v4();
    await _storage.write(key, requestId);
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/firebase/user/data/purchase'),
          headers: await _headers(),
          body: jsonEncode({
            'plan_id': planId,
            'phone': phone,
            'request_id': requestId,
            'expected_price': expectedPrice,
          }),
        )
        .timeout(const Duration(seconds: 35));
    final data = jsonDecode(response.body);
    if (data is! Map || response.statusCode != 200) {
      if (response.statusCode == 409 || response.statusCode == 422) {
        await _storage.remove(key);
      }
      throw StateError(data is Map
          ? data['message']?.toString() ?? 'Could not buy data.'
          : 'Could not buy data.');
    }
    final reference = data['reference']?.toString() ?? '';
    final status = data['status']?.toString() ?? '';
    if (reference.isEmpty || status.isEmpty) {
      throw StateError('Purchase status is unavailable.');
    }
    if (status != 'pending') await _storage.remove(key);
    return (reference: reference, status: status);
  }

  static Future<({String reference, String status})> purchaseAirtime({
    required String network,
    required String phone,
    required String amount,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/firebase/user/airtime/purchase'),
          headers: await _headers(),
          body: jsonEncode({
            'network': network,
            'phone': phone,
            'amount': amount.replaceAll(',', '')
          }),
        )
        .timeout(const Duration(seconds: 35));
    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data is! Map) {
      throw StateError(data is Map
          ? data['message']?.toString() ?? 'Could not buy airtime.'
          : 'Could not buy airtime.');
    }
    return (
      reference: data['reference']?.toString() ?? '',
      status: data['status']?.toString() ?? ''
    );
  }

  static Future<String> status({
    required String reference,
    required String planId,
    required String phone,
  }) async {
    final response = await http
        .get(
          Uri.parse(
              '${ApiConfig.baseUrl}/firebase/user/data/purchase/${Uri.encodeComponent(reference)}'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 22));
    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data is! Map) {
      throw StateError('Purchase status is unavailable.');
    }
    final state = data['status']?.toString() ?? 'pending';
    if (state != 'pending') await _storage.remove(_key(planId, phone));
    return state;
  }
}
