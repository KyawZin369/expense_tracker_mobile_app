import 'package:flutter/widgets.dart';

class AppConstants {
  // App Info
  static const String appName = 'Income & Expense Tracker';
  static const String appVersion = '1.0.0';

  // API Endpoints - UPDATE THIS WITH YOUR ACTUAL BACKEND URL
  static const String baseUrl = 'http://localhost:3000/api';
  
  // GraphQL Endpoint
  static const String graphqlUrl = 'http://localhost:3000/graphql';

  // HTTP Configuration
  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 10);
  static const int maxRetries = 3;
  static const int maxConnectionsPerHost = 10;

  // Storage Keys
  static const String userTokenKey = 'user_auth_token';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language_code';
  static const String currencyKey = 'currency_code';
  static const String lastSyncKey = 'last_sync_timestamp';

  // Development/Testing Token (TODO: Remove when login UI is implemented)
  static const String developmentToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOjMsImlhdCI6MTc1MzQyNjg2NywiZXhwIjoxNzU0MDMxNjY3fQ.w4p3i4DiFx54awEa9CSvnIB_iM_Po68hvmM8j7HZP0o';

  // Validation
  static const double maxTransactionAmount = 1000000.0;
  static const int maxDescriptionLength = 255;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 8.0;

  // // Default Categories
  // static const List<String> incomeCategories = [
  //   'Salary',
  //   'Freelance',
  //   'Investment',
  //   'Gift',
  //   'Other Income',
  // ];

  // static const List<String> expenseCategories = [
  //   'Food',
  //   'Transportation',
  //   'Entertainment',
  //   'Shopping',
  //   'Bills',
  //   'Healthcare',
  //   'Education',
  //   'Other Expense',
  // ];

  // Available Currencies
  static const List<String> availableCurrencies = [
    'USD', // US Dollar
    'MMK', // Myanmar Kyat
    'SGD', // Singapore Dollar
    'THB', // Thai Baht
    'VND', // Vietnamese Dong
    'MYR', // Malaysian Ringgit
    'IDR', // Indonesian Rupiah
  ];

  // Language
  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('my', 'MM'),
  ];

  // Environment configuration
  static const bool isProduction = bool.fromEnvironment('dart.vm.product');
  static const bool enableHttpLogging = !isProduction;

  // Cache settings
  static const Duration cacheValidityDuration = Duration(hours: 1);
  static const int maxCacheSize = 100;
}
