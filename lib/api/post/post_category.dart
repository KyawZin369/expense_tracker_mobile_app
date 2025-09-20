import 'package:flutter/material.dart';
import '../../models/transaction.dart';
import '../../services/http_service.dart';
import '../../services/api_service.dart';
import '../../core/constants/app_constants.dart';

class PostCategoryApi {
  static final PostCategoryApi _instance = PostCategoryApi._internal();
  factory PostCategoryApi() => _instance;
  PostCategoryApi._internal();

  final HttpService _httpService = HttpService();

  /// Create a new category
  Future<Map<String, dynamic>> createCategory({
    required String name,
    String? description,
    String? icon,
    required String type,
  }) async {
    try {
      final categoryData = {
        'name': name,
        'description': description,
        'type': type,
        'icon': icon,
      };

      final response = await _httpService.post(
        '/categories',
        body: categoryData,
        timeout: const Duration(seconds: 15), // Shorter timeout for writes
        maxRetries: 2, // Fewer retries to avoid duplicates
      );

      final jsonData = _httpService.parseJsonResponse(response);
      return jsonData;
    } catch (e) {
      throw ApiException('Failed to create category: ${e.toString()}');
    }
  }
}
