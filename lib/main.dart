import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'providers/transaction_provider.dart';
import 'providers/app_settings_provider.dart';
import 'providers/auth_provider.dart';
import 'services/storage_service.dart';
import 'services/http_service.dart';
import 'services/api_service.dart';
import 'services/cache_service.dart';
import 'services/token_service.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'screens/dashboard_screen.dart';
import 'navigation/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services for production
  final storageService = StorageService();
  final httpService = HttpService();
  final cacheService = CacheService();
  final apiService = ApiService();
  final tokenService = TokenService();

  // Initialize storage service (for app settings)
  await storageService.init();

  // Initialize cache service with production settings
  cacheService.init(
    maxSize: 200, // Larger cache for better performance
    defaultTtl: const Duration(hours: 1),
  );

  // Initialize HTTP service with production-optimized settings
  await httpService.init();

  // Initialize token service and set development token if needed
  await tokenService.init();
  if (!tokenService.isAuthenticated) {
    await tokenService.setDevelopmentToken();
  }

  // Initialize API service with stored authentication
  await apiService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: Consumer2<AppSettingsProvider, AuthProvider>(
        builder: (context, appSettings, authProvider, child) {
          // Initialize app settings on first build
          if (!appSettings.isInitialized) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              appSettings.initialize();
              authProvider.init();
            });
          }

          return MaterialApp(
            title: 'Income & Expense Tracker',
            debugShowCheckedModeBanner: false,

            // Theme configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appSettings.themeMode,

            // Internationalization (commented out until dependencies are added)
            // locale: appSettings.locale,
            // localizationsDelegates: const [
            //   AppLocalizations.delegate,
            //   GlobalMaterialLocalizations.delegate,
            //   GlobalWidgetsLocalizations.delegate,
            //   GlobalCupertinoLocalizations.delegate,
            // ],
            // supportedLocales: const [
            //   Locale('en'), // English
            //   Locale('es'), // Spanish
            // ],

            // Navigation
            home: const MainNavigationScreen(),

            // Route configuration
            routes: {'/dashboard': (context) => const DashboardScreen()},
          );
        },
      ),
    );
  }
}
