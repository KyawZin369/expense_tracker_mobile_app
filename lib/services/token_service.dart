import 'storage_service.dart';
import 'http_service.dart';
import '../core/constants/app_constants.dart';

class TokenService {
  static final TokenService _instance = TokenService._internal();
  factory TokenService() => _instance;
  TokenService._internal();

  final StorageService _storageService = StorageService();
  final HttpService _httpService = HttpService();

  String? _currentToken;

  /// Get the current authentication token
  String? get currentToken => _currentToken;

  /// Check if user is authenticated (has valid token)
  bool get isAuthenticated =>
      _currentToken != null && _currentToken!.isNotEmpty;

  /// Initialize token service
  /// This should be called during app startup
  Future<void> init() async {
    await _loadTokenFromStorage();
  }

  /// Set authentication token
  /// This will store the token and configure HTTP service
  Future<void> setToken(String token) async {
    _currentToken = token;

    // Store token in persistent storage
    await _storageService.setString(AppConstants.userTokenKey, token);

    // Configure HTTP service to use this token
    _httpService.setAuthToken(token);

    print('✅ Token set and configured for API requests');
  }

  /// Clear authentication token (logout)
  Future<void> clearToken() async {
    _currentToken = null;

    // Remove token from storage
    await _storageService.remove(AppConstants.userTokenKey);

    // Clear token from HTTP service
    _httpService.clearAuthToken();

    print('✅ Token cleared - user logged out');
  }

  /// Load token from storage (called during app startup)
  Future<void> _loadTokenFromStorage() async {
    final storedToken = _storageService.getString(AppConstants.userTokenKey);

    if (storedToken != null && storedToken.isNotEmpty) {
      _currentToken = storedToken;
      _httpService.setAuthToken(storedToken);
      print('✅ Token loaded from storage');
    } else {
      print('ℹ️ No token found in storage');
    }
  }

  /// Set development token (for testing without login UI)
  Future<void> setDevelopmentToken() async {
    await setToken(AppConstants.developmentToken);
    print('✅ Development token set');
  }

  /// Refresh token if needed (placeholder for future implementation)
  Future<bool> refreshTokenIfNeeded() async {
    // TODO: Implement token refresh logic when backend supports it
    // For now, just check if token exists
    return isAuthenticated;
  }

  /// Validate current token (placeholder for future implementation)
  Future<bool> validateToken() async {
    // TODO: Implement token validation with backend
    // For now, just check if token exists and is not empty
    return isAuthenticated;
  }

  /// Handle login with credentials (placeholder for future implementation)
  Future<String?> login(String email, String password) async {
    // TODO: This will call ApiService.authenticate() when login UI is ready
    // For now, return null to indicate not implemented
    return null;
  }

  /// Handle logout
  Future<void> logout() async {
    await clearToken();
    // TODO: Call ApiService.logout() when backend logout endpoint is ready
  }
}
