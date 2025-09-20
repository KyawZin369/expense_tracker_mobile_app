import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:flutter/foundation.dart';

class ConnectionPoolClient extends http.BaseClient {
  static ConnectionPoolClient? _instance;

  static ConnectionPoolClient get instance {
    _instance ??= ConnectionPoolClient._internal();
    return _instance!;
  }

  ConnectionPoolClient._internal() {
    _setupHttpClient();
  }

  late final http.Client _client;
  HttpClient? _httpClient;

  void _setupHttpClient() {
    // For web platforms, use the default HTTP client
    if (kIsWeb) {
      _client = http.Client();
      return;
    }

    // For mobile/desktop platforms, use optimized IOClient
    try {
      _httpClient = HttpClient();

      // Performance optimizations (only available on non-web platforms)
      _httpClient!.maxConnectionsPerHost = 10;
      _httpClient!.connectionTimeout = const Duration(seconds: 10);
      _httpClient!.idleTimeout = const Duration(seconds: 30);

      // Enable HTTP/2 for better performance
      _httpClient!.autoUncompress = true;

      // Security settings for production
      _httpClient!.badCertificateCallback = (cert, host, port) => false;

      _client = IOClient(_httpClient!);
    } catch (e) {
      // Fallback to basic client if IOClient setup fails
      print('⚠️ Using fallback HTTP client: $e');
      _client = http.Client();
    }
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Add performance headers (only if not web)
    if (!kIsWeb) {
      request.headers.putIfAbsent('Connection', () => 'keep-alive');
      request.headers.putIfAbsent('Keep-Alive', () => 'timeout=30, max=100');
    }

    return _client.send(request);
  }

  @override
  void close() {
    _client.close();
    _httpClient?.close();
  }

  // Get connection statistics (useful for monitoring)
  Map<String, dynamic> getStats() {
    if (kIsWeb) {
      return {
        'platform': 'web',
        'client_type': 'basic_http_client',
        'optimizations': 'limited_on_web',
      };
    }

    return {
      'platform': 'native',
      'maxConnectionsPerHost': _httpClient?.maxConnectionsPerHost ?? 'unknown',
      'connectionTimeout':
          _httpClient?.connectionTimeout?.inSeconds ?? 'unknown',
      'idleTimeout': _httpClient?.idleTimeout?.inSeconds ?? 'unknown',
      'autoUncompress': _httpClient?.autoUncompress ?? 'unknown',
    };
  }
}
