import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BitelWalletCycleService {
  BitelWalletCycleService._();

  static final _db = FirebaseFirestore.instance;

  static String _todayKey(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';

  /// Runs on app/dashboard/summary load:
  /// 1. Credits 2% daily drop to `earningKobo` once per day after 12:00 AM.
  /// 2. Completes any capital liquidation whose 71-hour wait has elapsed,
  ///    moving `ngnKobo` (Available Balance) down into `earningKobo`.
  static Future<void> processPendingCycles([String? uidOverride]) async {
    final uid = uidOverride ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;

    final userRef = _db.collection('users').doc(uid);
    final now = DateTime.now();
    final today = _todayKey(now);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      if (!snap.exists) return;
      final data = snap.data() ?? <String, dynamic>{};
      final wallet = Map<String, dynamic>.from(
        (data['wallet'] as Map?) ?? <String, dynamic>{},
      );

      int ngnKobo = (wallet['ngnKobo'] as num?)?.toInt() ?? 0;
      int earningKobo = (wallet['earningKobo'] as num?)?.toInt() ?? 0;
      final updates = <String, dynamic>{};

      // 1. Check 71-hour capital liquidation maturation
      final liqReqRaw = data['liquidationRequestedAt'];
      if (liqReqRaw is Timestamp) {
        final requestedAt = liqReqRaw.toDate();
        if (now.difference(requestedAt) >= const Duration(hours: 71) &&
            ngnKobo > 0) {
          final moved = ngnKobo;
          earningKobo += moved;
          ngnKobo = 0;
          updates['wallet.ngnKobo'] = 0;
          updates['wallet.earningKobo'] = earningKobo;
          updates['liquidationRequestedAt'] = FieldValue.delete();
          updates['liquidationAmountKobo'] = FieldValue.delete();

          final ledgerRef = _db.collection('walletLedger').doc();
          tx.set(ledgerRef, {
            'uid': uid,
            'type': 'liquidation',
            'amountKobo': moved,
            'status': 'completed',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      // 2. Check 2% daily drop at 12:00 AM into Available Earnings
      final lastDrop = data['lastDailyDropDate']?.toString();
      if (lastDrop != today && earningKobo > 0) {
        final bonusKobo = (earningKobo * 0.02).round();
        if (bonusKobo > 0) {
          earningKobo += bonusKobo;
          updates['wallet.earningKobo'] = earningKobo;
          updates['lastDailyDropDate'] = today;

          final ledgerRef = _db.collection('walletLedger').doc();
          tx.set(ledgerRef, {
            'uid': uid,
            'type': 'bonus',
            'amountKobo': bonusKobo,
            'status': 'completed',
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          updates['lastDailyDropDate'] = today;
        }
      }

      if (updates.isNotEmpty) {
        tx.update(userRef, updates);
      }
    });
  }

  /// Requests capital liquidation; after 71 hours, all `ngnKobo` moves to `earningKobo`.
  static Future<void> requestCapitalLiquidation() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to liquidate your capital.');

    final userRef = _db.collection('users').doc(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final data = snap.data() ?? <String, dynamic>{};
      final wallet = Map<String, dynamic>.from(
        (data['wallet'] as Map?) ?? <String, dynamic>{},
      );
      final ngnKobo = (wallet['ngnKobo'] as num?)?.toInt() ?? 0;
      if (ngnKobo <= 0) {
        throw StateError('No Available Balance to liquidate.');
      }
      if (data['liquidationRequestedAt'] != null) {
        throw StateError('A capital liquidation is already in progress.');
      }

      tx.update(userRef, {
        'liquidationRequestedAt': FieldValue.serverTimestamp(),
        'liquidationAmountKobo': ngnKobo,
      });

      final ledgerRef = _db.collection('walletLedger').doc();
      tx.set(ledgerRef, {
        'uid': uid,
        'type': 'liquidating',
        'amountKobo': ngnKobo,
        'status': 'pending_71h',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
