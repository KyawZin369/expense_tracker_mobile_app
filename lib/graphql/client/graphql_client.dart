import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../services/token_service.dart';

/// GraphQL Client Configuration
/// This class provides a singleton GraphQL client instance
class GraphQLClientConfig {
  static final GraphQLClientConfig _instance = GraphQLClientConfig._internal();
  factory GraphQLClientConfig() => _instance;
  GraphQLClientConfig._internal();

  final TokenService _tokenService = TokenService();
  GraphQLClient? _client;
  ValueNotifier<GraphQLClient>? _clientNotifier;

  /// Initialize GraphQL client
  void init() {
    final HttpLink httpLink = HttpLink(
      AppConstants.graphqlUrl,
      defaultHeaders: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': '${AppConstants.appName}/${AppConstants.appVersion}',
      },
    );

    // Create auth link to add token to requests
    final AuthLink authLink = AuthLink(
      getToken: () async {
        final token = _tokenService.currentToken;
        if (token != null && token.isNotEmpty) {
          return 'Bearer $token';
        }
        return null;
      },
    );

    // Chain links: auth -> http
    final Link link = authLink.concat(httpLink);

    _client = GraphQLClient(
      link: link,
      cache: GraphQLCache(
        store: HiveStore(),
      ),
    );

    _clientNotifier = ValueNotifier<GraphQLClient>(_client!);
  }

  /// Get GraphQL client instance
  GraphQLClient get client {
    if (_client == null) {
      init();
    }
    return _client!;
  }

  /// Get client notifier for GraphQLProvider
  ValueNotifier<GraphQLClient> get clientNotifier {
    if (_clientNotifier == null) {
      init();
    }
    return _clientNotifier!;
  }

  /// Update authentication token
  void updateAuthToken() {
    // Reinitialize client to pick up new token
    init();
  }

  /// Clear client (for logout)
  void clear() {
    _client = null;
    _clientNotifier = null;
  }
}

