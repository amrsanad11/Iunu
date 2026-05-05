import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache entry with data and expiration time
class CacheEntry {
  final String data;
  final DateTime expiresAt;

  CacheEntry({required this.data, required this.expiresAt});

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Map<String, dynamic> toJson() => {
    'data': data,
    'expiresAt': expiresAt.toIso8601String(),
  };

  factory CacheEntry.fromJson(Map<String, dynamic> json) => CacheEntry(
    data: json['data'],
    expiresAt: DateTime.parse(json['expiresAt']),
  );
}

/// Response cache manager with TTL (Time To Live) support
class CacheManager {
  static const String _cachePrefix = 'cache_';
  static const int _maxCacheSize = 100; // Maximum number of cached entries

  final SharedPreferences _prefs;

  CacheManager(this._prefs);

  /// Get cached data if available and not expired
  Future<String?> get(String key) async {
    try {
      final cacheKey = _cachePrefix + key;
      final cachedJson = _prefs.getString(cacheKey);

      if (cachedJson == null) return null;

      final entry = CacheEntry.fromJson(jsonDecode(cachedJson));

      if (entry.isExpired) {
        await delete(key);
        return null;
      }

      return entry.data;
    } catch (e) {
      print('Cache get error: $e');
      return null;
    }
  }

  /// Store data in cache with TTL
  Future<void> set(String key, String data, Duration ttl) async {
    try {
      final cacheKey = _cachePrefix + key;
      final expiresAt = DateTime.now().add(ttl);
      final entry = CacheEntry(data: data, expiresAt: expiresAt);

      await _prefs.setString(cacheKey, jsonEncode(entry.toJson()));

      // Enforce cache size limit
      await _enforceCacheLimit();
    } catch (e) {
      print('Cache set error: $e');
    }
  }

  /// Delete specific cache entry
  Future<void> delete(String key) async {
    try {
      final cacheKey = _cachePrefix + key;
      await _prefs.remove(cacheKey);
    } catch (e) {
      print('Cache delete error: $e');
    }
  }

  /// Clear all cache entries
  Future<void> clearAll() async {
    try {
      final keys = _prefs.getKeys();
      final cacheKeys = keys.where((k) => k.startsWith(_cachePrefix));

      for (final key in cacheKeys) {
        await _prefs.remove(key);
      }
    } catch (e) {
      print('Cache clear error: $e');
    }
  }

  /// Clear expired cache entries
  Future<void> clearExpired() async {
    try {
      final keys = _prefs.getKeys();
      final cacheKeys = keys.where((k) => k.startsWith(_cachePrefix));

      for (final key in cacheKeys) {
        final cachedJson = _prefs.getString(key);
        if (cachedJson != null) {
          final entry = CacheEntry.fromJson(jsonDecode(cachedJson));
          if (entry.isExpired) {
            await _prefs.remove(key);
          }
        }
      }
    } catch (e) {
      print('Cache clear expired error: $e');
    }
  }

  /// Enforce cache size limit using LRU (Least Recently Used) eviction
  Future<void> _enforceCacheLimit() async {
    try {
      final keys = _prefs.getKeys();
      final cacheKeys = keys.where((k) => k.startsWith(_cachePrefix)).toList();

      if (cacheKeys.length > _maxCacheSize) {
        // Sort by expiration time (oldest first)
        final entries = <String, DateTime>{};
        for (final key in cacheKeys) {
          final cachedJson = _prefs.getString(key);
          if (cachedJson != null) {
            final entry = CacheEntry.fromJson(jsonDecode(cachedJson));
            entries[key] = entry.expiresAt;
          }
        }

        final sortedKeys = entries.keys.toList()
          ..sort((a, b) => entries[a]!.compareTo(entries[b]!));

        // Remove oldest entries
        final toRemove = sortedKeys.take(cacheKeys.length - _maxCacheSize);
        for (final key in toRemove) {
          await _prefs.remove(key);
        }
      }
    } catch (e) {
      print('Cache enforce limit error: $e');
    }
  }

  /// Generate cache key from URL and params
  static String generateKey(String url, [Map<String, dynamic>? params]) {
    if (params == null || params.isEmpty) {
      return url.hashCode.toString();
    }
    final sortedParams = Map.fromEntries(
      params.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    return '${url}_${jsonEncode(sortedParams)}'.hashCode.toString();
  }
}

/// Cache TTL configurations for different endpoints
class CacheTTL {
  static const Duration products = Duration(minutes: 5);
  static const Duration categories = Duration(hours: 1);
  static const Duration home = Duration(minutes: 5);
  static const Duration profile = Duration(minutes: 10);
  static const Duration orders = Duration(minutes: 2);
  static const Duration cart = Duration(seconds: 30);
  static const Duration search = Duration(minutes: 3);
  static const Duration notifications = Duration(minutes: 1);
}
