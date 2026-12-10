import 'package:get_storage/get_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final DateTime createdAt;
  final bool isRead;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) =>
      AppNotificationItem(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
        type: json['type']?.toString() ?? 'general',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.now(),
        isRead: json['isRead'] == true,
      );
}

class NotificationStore {
  NotificationStore._();

  static String get _storageKey =>
      'app_notifications_${FirebaseAuth.instance.currentUser?.uid ?? 'guest'}';
  static String get _seededKey =>
      'app_notifications_seeded_${FirebaseAuth.instance.currentUser?.uid ?? 'guest'}';
  static final _box = GetStorage();
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static int get unreadCount => getAll().where((item) => !item.isRead).length;

  static List<AppNotificationItem> getAll() {
    if (_box.read<bool>(_seededKey) != true) {
      _box.write(_seededKey, true);
      _box.write(_storageKey, <Map<String, dynamic>>[]);
      return const [];
    }
    final raw = _box.read<List<dynamic>>(_storageKey);
    if (raw == null) return const [];
    return raw
        .whereType<Map>()
        .map((e) => AppNotificationItem.fromJson(Map<String, dynamic>.from(e)))
        .where((item) =>
            item.title != 'Welcome to Bitel' &&
            item.title != 'Free Bank Transfers Available')
        .toList();
  }

  static void addNotification({
    required String title,
    required String message,
    String type = 'general',
  }) {
    final now = DateTime.now();
    final item = AppNotificationItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      message: message,
      type: type,
      createdAt: now,
    );
    final updated =
        [item.toJson(), ...getAll().map((e) => e.toJson())].take(50).toList();
    _box.write(_storageKey, updated);
    revision.value++;
  }

  static void markRead(String id) {
    final items = getAll();
    _box.write(
        _storageKey,
        items
            .map((item) => AppNotificationItem(
                  id: item.id,
                  title: item.title,
                  message: item.message,
                  type: item.type,
                  createdAt: item.createdAt,
                  isRead: item.id == id ? true : item.isRead,
                ).toJson())
            .toList());
    revision.value++;
  }

  static void remove(String id) {
    _box.write(
        _storageKey,
        getAll()
            .where((item) => item.id != id)
            .map((item) => item.toJson())
            .toList());
    revision.value++;
  }

  static void markAllRead() {
    final items = getAll();
    if (items.isEmpty) return;
    _box.write(
      _storageKey,
      items
          .map((e) => AppNotificationItem(
                id: e.id,
                title: e.title,
                message: e.message,
                type: e.type,
                createdAt: e.createdAt,
                isRead: true,
              ).toJson())
          .toList(),
    );
    revision.value++;
  }

  static void clearAll() {
    _box.remove(_storageKey);
    revision.value++;
  }
}
