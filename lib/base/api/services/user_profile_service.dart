import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../utils/local_storage.dart';

class UserProfileService {
  UserProfileService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _firestore.collection('users').doc(uid);

  static bool _canUseLocalFallback(FirebaseException error) =>
      error.code == 'permission-denied' || error.code == 'unavailable';

  static Map<String, dynamic>? _localProfile(User user) {
    if (LocalStorage.profileUid != user.uid) return null;
    final fullName = LocalStorage.fullName.trim();
    final whatsappNumber = LocalStorage.phoneNumber.trim();
    if (fullName.isEmpty && whatsappNumber.isEmpty) return null;

    return {
      'email': user.email ?? LocalStorage.email,
      'fullName': fullName,
      'whatsappNumber': whatsappNumber,
      'profileCompleted': fullName.isNotEmpty && whatsappNumber.isNotEmpty,
    };
  }

  static Future<bool> emailExists(String email) async {
    try {
      final normalized = email.trim().toLowerCase();
      final snap = await _firestore
          .collection('users')
          .where('email', isEqualTo: normalized)
          .limit(1)
          .get();
      return snap.docs.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isProfileComplete(User user) async {
    try {
      final snapshot = await _userRef(user.uid).get();
      final data = snapshot.data();
      return snapshot.exists && data?['profileCompleted'] == true;
    } on FirebaseException catch (error) {
      if (!_canUseLocalFallback(error)) rethrow;
      debugPrint('Firestore unavailable; checking the local profile instead.');
      return _localProfile(user)?['profileCompleted'] == true;
    }
  }

  static Future<Map<String, dynamic>?> getProfile(User user) async {
    try {
      final snapshot = await _userRef(user.uid).get();
      return snapshot.data();
    } on FirebaseException catch (error) {
      if (!_canUseLocalFallback(error)) rethrow;
      debugPrint('Firestore unavailable; loading the local profile instead.');
      return _localProfile(user);
    }
  }

  static Future<void> saveProfile({
    required User user,
    required String fullName,
    required String whatsappNumber,
    String? referralCode,
  }) async {
    final normalizedName = fullName.trim();
    final normalizedWhatsapp = whatsappNumber.trim();
    final normalizedEmail = user.email?.trim().toLowerCase();
    final data = <String, dynamic>{
      'email': normalizedEmail,
      'fullName': normalizedName,
      'whatsappNumber': normalizedWhatsapp,
      'referralCode': referralCode?.trim().toUpperCase() ?? '',
      'profileCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Keep the authenticated user usable even when the optional cloud profile
    // store is unavailable. The profile can be synced on a later save.
    await LocalStorage.save(
      email: user.email,
      fullName: normalizedName,
      phoneNumber: normalizedWhatsapp,
      profileUid: user.uid,
    );
    if (user.displayName != normalizedName) {
      await user.updateDisplayName(normalizedName);
    }

    try {
      final ref = _userRef(user.uid);
      final existing = await ref.get();
      if (!existing.exists) data['createdAt'] = FieldValue.serverTimestamp();
      await ref.set(data, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      if (!_canUseLocalFallback(error)) rethrow;
      debugPrint(
        'Firestore profile save skipped (${error.code}); profile saved locally.',
      );
    }
  }
}
