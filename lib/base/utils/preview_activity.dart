import 'package:flutter/foundation.dart';

import '../../views/logs/model/transaction_history_model.dart';

/// Explicit local preview only. No wallet, ledger, or provider record is created.
class PreviewActivity {
  PreviewActivity._();

  static const enabled =
      kDebugMode && bool.fromEnvironment('BITEL_DEMO_PREVIEW');

  static List<Transaction> transactions() {
    if (!enabled) return const [];
    final now = DateTime.now();
    return [
      _transaction('ADD-MONEY', 'PREVIEW-DEP-001', 50000, now),
      _transaction('AIRTIME', 'PREVIEW-AIR-002', 1500,
          now.subtract(const Duration(minutes: 18))),
      _transaction('DATA', 'PREVIEW-DATA-003', 2500,
          now.subtract(const Duration(hours: 2))),
    ];
  }

  static Transaction _transaction(
      String type, String id, double amount, DateTime createdAt) {
    return Transaction(
      type: type,
      trxId: id,
      requestAmount: amount,
      requestCurrency: 'NGN',
      totalCharge: 0,
      totalPayable: amount,
      receiveAmount: amount,
      status: 1,
      createdAt: createdAt,
      remark: 'Preview only - no payment or purchase occurred',
    );
  }
}
