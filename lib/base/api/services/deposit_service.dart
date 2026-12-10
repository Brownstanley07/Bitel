import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../endpoint/api_endpoint.dart';

class DepositService {
  DepositService._();

  static final ValueNotifier<int> earningsRevision = ValueNotifier<int>(0);
  static final ValueNotifier<int> balanceRevision = ValueNotifier<int>(0);
  static double? confirmedEarningsBalance;
  static double? confirmedAvailableBalance;

  static void notifyEarningsChanged() {
    confirmedEarningsBalance = null;
    earningsRevision.value++;
  }

  static Future<double> balance() async {
    final data = await _balances();
    return double.parse(data['balance'].toString());
  }

  static Future<double> earningBalance() async {
    final data = await _balances();
    return double.parse(data['earning_balance'].toString());
  }

  static Future<Map<String, dynamic>> _balances() async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/firebase/user/wallet/balance'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw StateError('Balance unavailable.');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data;
  }

  static Future<Map<String, String>> _headers() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in before making a deposit.');
    final token = await user.getIdToken();
    if (token == null || token.isEmpty)
      throw StateError('Your session has expired. Sign in again.');
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token'
    };
  }

  static Future<({String id, Uri checkoutUrl})> create({
    required String currency,
    required String amount,
    String destination = 'available',
  }) async {
    if (currency.toUpperCase() != 'NGN') {
      throw StateError('Only NGN checkout is currently available.');
    }
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/firebase/user/deposit/checkout'),
          headers: await _headers(),
          body: jsonEncode({
            'amount': amount.replaceAll(',', ''),
            'destination': destination,
          }),
        )
        .timeout(const Duration(seconds: 25));
    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data is! Map) {
      throw StateError(data is Map
          ? data['message']?.toString() ?? 'Checkout could not start.'
          : 'Checkout could not start.');
    }
    final id = data['reference'];
    final url = Uri.tryParse(data['checkout_url']?.toString() ?? '');
    if (id is! String ||
        url == null ||
        url.scheme != 'https' ||
        url.host != 'checkout.paystack.com') {
      throw StateError('Invalid Paystack checkout response.');
    }
    return (id: id, checkoutUrl: url);
  }

  static Future<String> confirm(String depositId) async {
    final response = await http
        .post(
          Uri.parse(
              '${ApiConfig.baseUrl}/firebase/user/deposit/${Uri.encodeComponent(depositId)}/confirm'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 25));
    final data = jsonDecode(response.body);
    if (response.statusCode != 200 ||
        data is! Map ||
        data['status'] is! String) {
      throw StateError(data is Map
          ? data['message']?.toString() ?? 'Payment could not be verified.'
          : 'Payment could not be verified.');
    }
    if (data['status'] == 'paid') {
      final earnings = double.tryParse(data['earning_balance'].toString());
      final available = double.tryParse(data['balance'].toString());
      if (earnings != null) confirmedEarningsBalance = earnings;
      if (available != null) confirmedAvailableBalance = available;
      if (data['destination'] == 'earnings') {
        earningsRevision.value++;
      } else {
        balanceRevision.value++;
      }
    }
    return data['status'] as String;
  }
}
