import 'dart:async';
import 'dart:collection';
import '../core/constants/app_constants.dart';

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  // Main cache storage using LinkedHashMap for LRU ordering
  final LinkedHashMap<String, CacheEntry> _cache = LinkedHashMap();

  // Maximum cache size to prevent memory issues
  int _maxCacheSize = AppConstants.maxCacheSize;

  // Default TTL for cache entries
  Duration _defaultTtl = AppConstants.cacheValidityDuration;

  /// Initialize cache service with custom settings
  void init({int? maxSize, Duration? defaultTtl}) {
    _maxCacheSize = maxSize ?? AppConstants.maxCacheSize;
    _defaultTtl = defaultTtl ?? AppConstants.cacheValidityDuration;

    // Start periodic cleanup timer
    _startPeriodicCleanup();
  }

  /// Get data from cache
  /// Returns null if key doesn't exist or has expired
  T? get<T>(String key) {
    final entry = _cache[key];

    if (entry == null) {
      return null;
    }

    // Check if entry has expired
    if (entry.isExpired) {
      _cache.remove(key);
      return null;
    }

    // Move to end for LRU (most recently used)
    _cache.remove(key);
    _cache[key] = entry.copyWith(lastAccessed: DateTime.now());

    return entry.data as T?;
  }

  /// Set data in cache with optional TTL
  void set<T>(String key, T data, {Duration? ttl}) {
    final duration = ttl ?? _defaultTtl;
    final expiry = DateTime.now().add(duration);

    // Remove existing entry if present
    _cache.remove(key);

    // Add new entry
    _cache[key] = CacheEntry(
      data: data,
      expiry: expiry,
      lastAccessed: DateTime.now(),
      createdAt: DateTime.now(),
    );

    // Enforce cache size limit with LRU eviction
    _enforceMaxSize();
  }

  /// Check if key exists and is valid (not expired)
  bool contains(String key) {
    final entry = _cache[key];
    if (entry == null || entry.isExpired) {
      if (entry != null) _cache.remove(key);
      return false;
    }
    return true;
  }

  /// Remove specific key from cache
  void remove(String key) {
    _cache.remove(key);
  }

  /// Remove all keys matching a pattern
  void removePattern(String pattern) {
    final regex = RegExp(pattern);
    final keysToRemove = _cache.keys
        .where((key) => regex.hasMatch(key))
        .toList();

    for (final key in keysToRemove) {
      _cache.remove(key);
    }
  }

  /// Clear all cache entries
  void clear() {
    _cache.clear();
  }

  /// Clear expired entries
  void clearExpired() {
    final now = DateTime.now();
    final expiredKeys = _cache.entries
        .where((entry) => entry.value.expiry.isBefore(now))
        .map((entry) => entry.key)
        .toList();

    for (final key in expiredKeys) {
      _cache.remove(key);
    }
  }

  /// Get or set pattern - returns cached data or executes function and caches result
  Future<T> getOrSet<T>(
    String key,
    Future<T> Function() fetchFunction, {
    Duration? ttl,
  }) async {
    // Try to get from cache first
    final cached = get<T>(key);
    if (cached != null) {
      return cached;
    }

    // Not in cache, fetch and store
    final data = await fetchFunction();
    set(key, data, ttl: ttl);
    return data;
  }

  /// Get with fallback to stale data if fetch fails
  Future<T?> getWithStale<T>(
    String key,
    Future<T> Function() fetchFunction, {
    Duration? ttl,
  }) async {
    try {
      // Try to fetch fresh data
      final data = await fetchFunction();
      set(key, data, ttl: ttl);
      return data;
    } catch (e) {
      // Fetch failed, return stale data if available
      final entry = _cache[key];
      if (entry != null) {
        print('⚠️ Using stale cache for $key due to error: $e');
        return entry.data as T?;
      }
      rethrow;
    }
  }

  /// Preload cache with multiple entries
  void preload(Map<String, dynamic> entries, {Duration? ttl}) {
    entries.forEach((key, value) {
      set(key, value, ttl: ttl);
    });
  }

  /// Get cache statistics
  CacheStats getStats() {
    final now = DateTime.now();
    int expiredCount = 0;
    int totalSize = 0;
    Duration oldestAge = Duration.zero;
    Duration newestAge = Duration.zero;

    for (final entry in _cache.values) {
      if (entry.isExpired) expiredCount++;

      final age = now.difference(entry.createdAt);
      if (oldestAge == Duration.zero || age > oldestAge) {
        oldestAge = age;
      }
      if (newestAge == Duration.zero || age < newestAge) {
        newestAge = age;
      }

      // Rough size estimation
      totalSize += _estimateEntrySize(entry);
    }

    return CacheStats(
      totalEntries: _cache.length,
      expiredEntries: expiredCount,
      maxSize: _maxCacheSize,
      estimatedSizeBytes: totalSize,
      hitRate: 0.0, // Would need tracking for accurate hit rate
      oldestEntryAge: oldestAge,
      newestEntryAge: newestAge,
      keys: _cache.keys.toList(),
    );
  }

  /// Export cache for backup/persistence
  Map<String, dynamic> export() {
    final now = DateTime.now();
    final validEntries = <String, dynamic>{};

    for (final entry in _cache.entries) {
      if (!entry.value.isExpired) {
        validEntries[entry.key] = {
          'data': entry.value.data,
          'expiry': entry.value.expiry.toIso8601String(),
          'createdAt': entry.value.createdAt.toIso8601String(),
        };
      }
    }

    return {
      'entries': validEntries,
      'exportedAt': now.toIso8601String(),
      'version': '1.0',
    };
  }

  /// Import cache from backup
  void import(Map<String, dynamic> data) {
    if (data['version'] != '1.0') {
      throw Exception('Unsupported cache version: ${data['version']}');
    }

    final entries = data['entries'] as Map<String, dynamic>;
    final now = DateTime.now();

    for (final entry in entries.entries) {
      final entryData = entry.value as Map<String, dynamic>;
      final expiry = DateTime.parse(entryData['expiry']);

      // Only import non-expired entries
      if (expiry.isAfter(now)) {
        _cache[entry.key] = CacheEntry(
          data: entryData['data'],
          expiry: expiry,
          lastAccessed: now,
          createdAt: DateTime.parse(entryData['createdAt']),
        );
      }
    }

    _enforceMaxSize();
  }

  /// Warmup cache with commonly accessed data
  Future<void> warmup(
    Map<String, Future<dynamic> Function()> warmupTasks,
  ) async {
    print('🔥 Warming up cache with ${warmupTasks.length} tasks...');

    final futures = warmupTasks.entries.map((entry) async {
      try {
        final data = await entry.value();
        set(entry.key, data);
        print('✅ Cached ${entry.key}');
      } catch (e) {
        print('❌ Failed to cache ${entry.key}: $e');
      }
    });

    await Future.wait(futures);
    print('🔥 Cache warmup completed');
  }

  /// Private methods

  void _enforceMaxSize() {
    while (_cache.length > _maxCacheSize) {
      // Remove least recently used (first in LinkedHashMap)
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }
  }

  int _estimateEntrySize(CacheEntry entry) {
    // Rough estimation - would need more sophisticated calculation for accuracy
    try {
      return entry.toString().length * 2; // Rough estimate
    } catch (e) {
      return 100; // Default fallback size
    }
  }

  Timer? _cleanupTimer;

  void _startPeriodicCleanup() {
    _cleanupTimer?.cancel();
    _cleanupTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      clearExpired();
    });
  }

  /// Dispose of resources
  void dispose() {
    _cleanupTimer?.cancel();
    _cache.clear();
  }
}

/// Cache entry model
class CacheEntry {
  final dynamic data;
  final DateTime expiry;
  final DateTime lastAccessed;
  final DateTime createdAt;

  const CacheEntry({
    required this.data,
    required this.expiry,
    required this.lastAccessed,
    required this.createdAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiry);

  Duration get age => DateTime.now().difference(createdAt);

  Duration get timeSinceAccess => DateTime.now().difference(lastAccessed);

  CacheEntry copyWith({
    dynamic data,
    DateTime? expiry,
    DateTime? lastAccessed,
    DateTime? createdAt,
  }) {
    return CacheEntry(
      data: data ?? this.data,
      expiry: expiry ?? this.expiry,
      lastAccessed: lastAccessed ?? this.lastAccessed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'CacheEntry(expired: $isExpired, age: ${age.inMinutes}m)';
  }
}

/// Cache statistics model
class CacheStats {
  final int totalEntries;
  final int expiredEntries;
  final int maxSize;
  final int estimatedSizeBytes;
  final double hitRate;
  final Duration oldestEntryAge;
  final Duration newestEntryAge;
  final List<String> keys;

  const CacheStats({
    required this.totalEntries,
    required this.expiredEntries,
    required this.maxSize,
    required this.estimatedSizeBytes,
    required this.hitRate,
    required this.oldestEntryAge,
    required this.newestEntryAge,
    required this.keys,
  });

  int get activeEntries => totalEntries - expiredEntries;
  double get fillPercentage => (totalEntries / maxSize) * 100;

  @override
  String toString() {
    return '''
Cache Statistics:
- Total Entries: $totalEntries
- Active Entries: $activeEntries  
- Expired Entries: $expiredEntries
- Fill Percentage: ${fillPercentage.toStringAsFixed(1)}%
- Estimated Size: ${(estimatedSizeBytes / 1024).toStringAsFixed(1)} KB
- Oldest Entry: ${oldestEntryAge.inMinutes}m ago
- Newest Entry: ${newestEntryAge.inMinutes}m ago
''';
  }
}

/// Cache utility functions
class CacheUtils {
  /// Generate cache key with parameters
  static String generateKey(String prefix, Map<String, dynamic> params) {
    final sortedKeys = params.keys.toList()..sort();
    final paramString = sortedKeys
        .map((key) => '$key:${params[key]}')
        .join('|');
    return '${prefix}_$paramString';
  }

  /// Generate cache key for paginated data
  static String generatePageKey(String prefix, int page, int limit) {
    return '${prefix}_page:${page}_limit:$limit';
  }

  /// Generate cache key for filtered data
  static String generateFilterKey(String prefix, Map<String, dynamic> filters) {
    return generateKey('${prefix}_filter', filters);
  }

  /// Generate cache key for user-specific data
  static String generateUserKey(String userId, String dataType) {
    return 'user:${userId}_$dataType';
  }
}

/// Cache configuration presets
class CachePresets {
  static const Duration shortTerm = Duration(minutes: 5);
  static const Duration mediumTerm = Duration(minutes: 30);
  static const Duration longTerm = Duration(hours: 2);
  static const Duration veryLongTerm = Duration(hours: 24);

  // Data-specific presets
  static const Duration userProfile = longTerm;
  static const Duration categories = veryLongTerm;
  static const Duration transactions = mediumTerm;
  static const Duration apiResponses = shortTerm;
}
