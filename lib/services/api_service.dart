import 'dart:convert';
import '../models/transaction.dart';
import '../core/constants/app_constants.dart';
import 'http_service.dart';
import 'storage_service.dart';
import 'cache_service.dart';
import 'token_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final HttpService _httpService = HttpService();
  final StorageService _storageService = StorageService();
  final CacheService _cache = CacheService();
  final TokenService _tokenService = TokenService();

  // Get all transactions with caching
  Future<List<Transaction>> getTransactions() async {
    const cacheKey = 'transactions_list';

    return await _cache.getWithStale<List<Transaction>>(cacheKey, () async {
          final response = await _httpService.get(
            '/transactions',
            timeout: AppConstants.defaultTimeout,
            maxRetries: AppConstants.maxRetries,
          );

          final jsonData = _httpService.parseJsonListResponse(response);
          return jsonData
              .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
              .toList();
        }, ttl: CachePresets.transactions) ??
        [];
  }

  // Create new transaction
  Future<Transaction> createTransaction(Transaction transaction) async {
    try {
      final response = await _httpService.post(
        '/transactions',
        body: transaction.toJson(),
        timeout: const Duration(seconds: 15), // Shorter timeout for writes
        maxRetries: 2, // Fewer retries for writes to avoid duplicates
      );

      final jsonData = _httpService.parseJsonResponse(response);
      final createdTransaction = Transaction.fromJson(jsonData);

      // Invalidate transactions cache
      _cache.removePattern(r'^transactions_');

      return createdTransaction;
    } catch (e) {
      throw ApiException('Failed to create transaction: ${e.toString()}');
    }
  }

  // Update transaction
  Future<Transaction> updateTransaction(
    String id,
    Transaction transaction,
  ) async {
    try {
      final response = await _httpService.put(
        '/transactions/$id',
        body: transaction.toJson(),
        timeout: const Duration(seconds: 15),
        maxRetries: 2,
      );

      final jsonData = _httpService.parseJsonResponse(response);
      final updatedTransaction = Transaction.fromJson(jsonData);

      // Invalidate relevant caches
      _cache.removePattern(r'^transactions_');
      _cache.remove(CacheUtils.generateKey('transaction', {'id': id}));

      return updatedTransaction;
    } catch (e) {
      throw ApiException('Failed to update transaction: ${e.toString()}');
    }
  }

  // Delete transaction
  Future<void> deleteTransaction(String id) async {
    try {
      await _httpService.delete(
        '/transactions/$id',
        timeout: const Duration(seconds: 15),
        maxRetries: 2,
      );

      // Invalidate relevant caches
      _cache.removePattern(r'^transactions_');
      _cache.remove(CacheUtils.generateKey('transaction', {'id': id}));
    } catch (e) {
      throw ApiException('Failed to delete transaction: ${e.toString()}');
    }
  }

  // Get single transaction
  Future<Transaction> getTransaction(String id) async {
    final cacheKey = CacheUtils.generateKey('transaction', {'id': id});

    return await _cache.getOrSet<Transaction>(cacheKey, () async {
      final response = await _httpService.get(
        '/transactions/$id',
        timeout: AppConstants.defaultTimeout,
      );

      final jsonData = _httpService.parseJsonResponse(response);
      return Transaction.fromJson(jsonData);
    }, ttl: CachePresets.longTerm);
  }

  // Get transactions with filters
  Future<List<Transaction>> getTransactionsFiltered({
    String? type,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    final filters = <String, dynamic>{};
    if (type != null) filters['type'] = type;
    if (category != null) filters['category'] = category;
    if (startDate != null) filters['start_date'] = startDate.toIso8601String();
    if (endDate != null) filters['end_date'] = endDate.toIso8601String();
    if (limit != null) filters['limit'] = limit;

    final cacheKey = CacheUtils.generateFilterKey('transactions', filters);

    return await _cache.getOrSet<List<Transaction>>(cacheKey, () async {
      final queryParams = <String, String>{};
      if (type != null) queryParams['type'] = type;
      if (category != null) queryParams['category'] = category;
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();
      if (limit != null) queryParams['limit'] = limit.toString();

      final uri = Uri(path: '/transactions', queryParameters: queryParams);

      final response = await _httpService.get(
        uri.toString(),
        timeout: AppConstants.defaultTimeout,
      );

      final jsonData = _httpService.parseJsonListResponse(response);
      return jsonData
          .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
          .toList();
    }, ttl: CachePresets.mediumTerm);
  }

  // Batch operations for better performance
  Future<List<Transaction>> createTransactionsBatch(
    List<Transaction> transactions,
  ) async {
    try {
      final response = await _httpService.post(
        '/transactions/batch',
        body: {'transactions': transactions.map((t) => t.toJson()).toList()},
        timeout: const Duration(
          seconds: 60,
        ), // Longer timeout for batch operations
        maxRetries: 1, // Single retry for batch to avoid complexity
      );

      final jsonData = _httpService.parseJsonResponse(response);
      final createdTransactions = (jsonData['transactions'] as List)
          .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
          .toList();

      // Invalidate transactions cache
      _cache.removePattern(r'^transactions_');

      return createdTransactions;
    } catch (e) {
      throw ApiException(
        'Failed to create transactions batch: ${e.toString()}',
      );
    }
  }

  // Authentication methods
  Future<String> authenticate(String email, String password) async {
    try {
      final response = await _httpService.post(
        '/auth/login',
        body: {'email': email, 'password': password},
        timeout: const Duration(seconds: 15),
      );

      final jsonData = _httpService.parseJsonResponse(response);
      final token = jsonData['token'] as String;

      // Use TokenService to handle token storage and configuration
      await _tokenService.setToken(token);

      // Cache user session info
      _cache.set(CacheUtils.generateUserKey(email, 'session'), {
        'token': token,
        'email': email,
        'login_time': DateTime.now().toIso8601String(),
      }, ttl: CachePresets.userProfile);

      return token;
    } catch (e) {
      throw ApiException('Authentication failed: ${e.toString()}');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _httpService.post('/auth/logout');
    } catch (e) {
      // Continue with logout even if request fails
    } finally {
      // Use TokenService to handle token clearing
      await _tokenService.clearToken();

      // Clear all caches
      _cache.clear();
    }
  }

  // Health check
  Future<bool> checkHealth() async {
    const cacheKey = 'api_health_check';

    // Health checks have very short cache time
    return await _cache.getOrSet<bool>(
      cacheKey,
      () async {
        final response = await _httpService.get(
          '/health',
          timeout: const Duration(seconds: 5),
          maxRetries: 1,
        );
        return response.statusCode == 200;
      },
      ttl: const Duration(minutes: 1), // Very short cache for health
    );
  }

  // Get transaction statistics with caching
  Future<Map<String, dynamic>> getTransactionStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filters = <String, dynamic>{};
    if (startDate != null) filters['start_date'] = startDate.toIso8601String();
    if (endDate != null) filters['end_date'] = endDate.toIso8601String();

    final cacheKey = CacheUtils.generateKey('transaction_stats', filters);

    return await _cache.getOrSet<Map<String, dynamic>>(cacheKey, () async {
      final queryParams = <String, String>{};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final uri = Uri(
        path: '/transactions/stats',
        queryParameters: queryParams,
      );

      final response = await _httpService.get(
        uri.toString(),
        timeout: const Duration(seconds: 20),
      );

      return _httpService.parseJsonResponse(response);
    }, ttl: CachePresets.mediumTerm);
  }

  // Preload commonly accessed data
  Future<void> preloadData() async {
    print('🔄 Preloading API data...');

    await _cache.warmup({
      'transactions_list': () => _fetchTransactionsFromAPI(),
      'transaction_stats': () => _fetchStatsFromAPI(),
    });
  }

  // Private helper methods for warmup
  Future<List<Transaction>> _fetchTransactionsFromAPI() async {
    final response = await _httpService.get(
      '/transactions',
      timeout: AppConstants.defaultTimeout,
    );
    final jsonData = _httpService.parseJsonListResponse(response);
    return jsonData
        .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _fetchStatsFromAPI() async {
    final response = await _httpService.get(
      '/transactions/stats',
      timeout: const Duration(seconds: 20),
    );
    return _httpService.parseJsonResponse(response);
  }

  // Cache management
  void invalidateTransactionCache() {
    _cache.removePattern(r'^transactions_');
  }

  void invalidateUserCache(String userId) {
    _cache.removePattern('user:$userId');
  }

  // Get cache statistics for monitoring
  Map<String, dynamic> getCacheStats() {
    return {
      'cache_stats': _cache.getStats().toString(),
      'cache_size': _cache.getStats().totalEntries,
    };
  }

  // Initialize service with stored token
  Future<void> init() async {
    // Initialize cache service
    _cache.init();

    // TokenService will handle token loading and HTTP service configuration
    await _tokenService.init();
  }
}

// Custom API exception
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message';
}
