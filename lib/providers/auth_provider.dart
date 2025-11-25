import 'package:flutter/material.dart';
import '../services/token_service.dart';

class AuthProvider extends ChangeNotifier {
  final TokenService _tokenService = TokenService();
  bool _isInitialized = false;

  /// Check if auth provider is initialized
  bool get isInitialized => _isInitialized;

  /// Get current authentication status
  bool get isAuthenticated => _isInitialized ? _tokenService.isAuthenticated : false;

  /// Get current token
  String? get currentToken => _tokenService.currentToken;

  /// Initialize auth provider
  Future<void> init() async {
    // TokenService is already initialized in main(), just sync state
    _isInitialized = true;
    notifyListeners();
  }

  /// Login with credentials (placeholder for future implementation)
  Future<bool> login(String email, String password) async {
    try {
      // TODO: This will use actual login when UI is implemented
      final token = await _tokenService.login(email, password);
      if (token != null) {
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Login failed: $e');
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    await _tokenService.logout();
    notifyListeners();
  }

  /// Set development token (for testing)
  Future<void> setDevelopmentToken() async {
    await _tokenService.setDevelopmentToken();
    notifyListeners();
  }

  /// Validate current token
  Future<bool> validateToken() async {
    final isValid = await _tokenService.validateToken();
    if (!isValid) {
      notifyListeners();
    }
    return isValid;
  }

  /// Refresh token if needed
  Future<bool> refreshTokenIfNeeded() async {
    final refreshed = await _tokenService.refreshTokenIfNeeded();
    if (refreshed) {
      notifyListeners();
    }
    return refreshed;
  }
}
