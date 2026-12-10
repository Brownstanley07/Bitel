import 'package:flutter/services.dart';

/// Lightweight `.env` loader using Flutter's bundled rootBundle.
class EnvConfig {
  EnvConfig._();

  static Map<String, String>? _cache;

  static Future<void> load() async {
    if (_cache != null) return;
    final map = <String, String>{};
    try {
      final raw = await rootBundle.loadString('.env');
      for (final line in raw.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        final eqIndex = trimmed.indexOf('=');
        if (eqIndex <= 0) continue;
        final key = trimmed.substring(0, eqIndex).trim();
        final value = trimmed.substring(eqIndex + 1).trim();
        map[key] = value;
      }
    } catch (_) {
      // Fallback to empty map if .env is not bundled
    }
    _cache = map;
  }

  static Future<String> get(String key, {String fallback = ''}) async {
    await load();
    final value = _cache?[key];
    return (value != null && value.isNotEmpty) ? value : fallback;
  }
}
