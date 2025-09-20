import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/constants/app_constants.dart';
import 'connection_pool.dart';

class HttpService {
  static final HttpService _instance = HttpService._internal();
  factory HttpService() => _instance;
  HttpService._internal();

  late http.Client _client;
  bool _isInitialized = false;

  // Production-optimized HTTP client configuration
  Future<void> init() async {
    if (_isInitialized) return;

    // Use optimized connection pool client for better performance
    _client = ConnectionPoolClient.instance;
    _isInitialized = true;
  }

  // Default headers for all requests (using a getter to make it mutable)
  final Map<String, String> _defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'User-Agent': '${AppConstants.appName}/${AppConstants.appVersion}',
  };

  // GET request with timeout and retry logic
  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
    int maxRetries = 3,
  }) async {
    await init();

    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final requestHeaders = {..._defaultHeaders, ...?headers};

    return _executeWithRetry(
      () => _client.get(uri, headers: requestHeaders).timeout(timeout),
      maxRetries,
    );
  }

  // POST request with timeout and retry logic
  Future<http.Response> post(
    String endpoint, {
    Object? body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
    int maxRetries = 3,
  }) async {
    await init();

    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final requestHeaders = {..._defaultHeaders, ...?headers};
    final requestBody = body != null ? jsonEncode(body) : null;

    return _executeWithRetry(
      () => _client
          .post(uri, headers: requestHeaders, body: requestBody)
          .timeout(timeout),
      maxRetries,
    );
  }

  // PUT request with timeout and retry logic
  Future<http.Response> put(
    String endpoint, {
    Object? body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
    int maxRetries = 3,
  }) async {
    await init();

    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final requestHeaders = {..._defaultHeaders, ...?headers};
    final requestBody = body != null ? jsonEncode(body) : null;

    return _executeWithRetry(
      () => _client
          .put(uri, headers: requestHeaders, body: requestBody)
          .timeout(timeout),
      maxRetries,
    );
  }

  // DELETE request with timeout and retry logic
  Future<http.Response> delete(
    String endpoint, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
    int maxRetries = 3,
  }) async {
    await init();

    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final requestHeaders = {..._defaultHeaders, ...?headers};

    return _executeWithRetry(
      () => _client.delete(uri, headers: requestHeaders).timeout(timeout),
      maxRetries,
    );
  }

  // Execute request with exponential backoff retry logic
  Future<http.Response> _executeWithRetry(
    Future<http.Response> Function() request,
    int maxRetries,
  ) async {
    int attempts = 0;

    while (attempts <= maxRetries) {
      try {
        final response = await request();

        // Check for successful response or non-retryable errors
        if (response.statusCode < 500 || attempts == maxRetries) {
          return response;
        }

        // Server error - retry with exponential backoff
        if (attempts < maxRetries) {
          final delay = Duration(
            milliseconds: (500 * (attempts + 1) * (attempts + 1)),
          );
          await Future.delayed(delay);
        }
      } catch (e) {
        if (attempts == maxRetries) rethrow;

        // Network error - retry with exponential backoff
        if (e is TimeoutException ||
            e is SocketException ||
            e is HttpException) {
          final delay = Duration(
            milliseconds: (500 * (attempts + 1) * (attempts + 1)),
          );
          await Future.delayed(delay);
        } else {
          rethrow; // Non-retryable error
        }
      }

      attempts++;
    }

    throw Exception('Max retries exceeded');
  }

  // Helper method to parse JSON responses safely
  Map<String, dynamic> parseJsonResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw HttpException(
          'Invalid JSON response: ${e.toString()}',
          statusCode: response.statusCode,
        );
      }
    } else {
      throw HttpException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  // Helper method to parse JSON list responses safely
  List<dynamic> parseJsonListResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return jsonDecode(response.body) as List<dynamic>;
      } catch (e) {
        throw HttpException(
          'Invalid JSON array response: ${e.toString()}',
          statusCode: response.statusCode,
        );
      }
    } else {
      throw HttpException(
        'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  // Add authentication token to headers
  void setAuthToken(String token) {
    _defaultHeaders['Authorization'] = 'Bearer $token';
  }

  // Remove authentication token
  void clearAuthToken() {
    _defaultHeaders.remove('Authorization');
  }

  // Check if client is healthy (can be extended with health checks)
  bool get isHealthy => _isInitialized;

  // Get connection statistics for monitoring
  Map<String, dynamic> getConnectionStats() {
    if (_client is ConnectionPoolClient) {
      return (_client as ConnectionPoolClient).getStats();
    }
    return {};
  }

  // Properly dispose of resources
  void dispose() {
    if (_isInitialized) {
      _client.close();
      _isInitialized = false;
    }
  }
}

// Custom exception for HTTP errors
class HttpException implements Exception {
  final String message;
  final int? statusCode;

  const HttpException(this.message, {this.statusCode});

  @override
  String toString() => 'HttpException: $message';
}
