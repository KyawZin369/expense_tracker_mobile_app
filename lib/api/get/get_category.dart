import '../../services/http_service.dart';
import '../../services/cache_service.dart';
import '../../core/constants/app_constants.dart';
import '../../services/api_service.dart';

class GetCategoryApi {
  static final GetCategoryApi _instance = GetCategoryApi._internal();
  factory GetCategoryApi() => _instance;
  GetCategoryApi._internal();

  final HttpService _httpService = HttpService();
  final CacheService _cache = CacheService();

  /// Get all categories with optional filtering by id and type
  /// Returns cached data if available and still valid
  Future<List<Map<String, dynamic>>> getAllCategories(String? type) async {
    // Create dynamic cache key based on parameters
    final cacheKey = CacheUtils.generateKey('categories', {
      if (type != null) 'type': type,
    });

    return await _cache.getWithStale<List<Map<String, dynamic>>>(
          cacheKey,
          () async {
            try {
              // Build query parameters
              final queryParams = <String, String>{};
              if (type != null && type.isNotEmpty) queryParams['type'] = type;

              // Build the endpoint with query parameters
              String endpoint = '/categories';
              if (queryParams.isNotEmpty) {
                final uri = Uri(path: endpoint, queryParameters: queryParams);
                endpoint = uri.toString();
              }

              final response = await _httpService.get(
                endpoint,
                timeout: const Duration(seconds: 20),
                maxRetries: 3,
              );

              // Parse the JSON response as an object (not array)
              final jsonData = _httpService.parseJsonResponse(response);

              // Check if API response indicates success
              if (jsonData['status'] == 'success') {
                // Extract the data array from the response
                final categoriesData = jsonData['data'] as List<dynamic>?;

                if (categoriesData != null) {
                  return categoriesData
                      .map((json) => json as Map<String, dynamic>)
                      .toList();
                } else {
                  print('Warning: API returned success but no data field');
                  return <Map<String, dynamic>>[];
                }
              } else {
                // API returned error status
                String errorMessage =
                    jsonData['message'] ?? 'Failed to fetch categories';
                throw ApiException('Failed to get categories: $errorMessage');
              }
            } catch (e) {
              // Re-throw ApiExceptions as-is
              if (e is ApiException) {
                rethrow;
              }
              // Wrap other exceptions
              throw ApiException('Failed to get categories: ${e.toString()}');
            }
          },
          ttl: CachePresets.categories,
        ) ??
        [];
  }
}
