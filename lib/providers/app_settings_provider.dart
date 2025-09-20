import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../core/constants/app_constants.dart';

class AppSettingsProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = AppConstants
      .supportedLocales
      .first; // Use first supported locale as default
  String _currency = 'USD';
  bool _isInitialized = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  String get currency => _currency;
  bool get isInitialized => _isInitialized;

  // Initialize settings from storage
  Future<void> initialize() async {
    try {
      // Load theme mode
      final themeString = _storageService.getString(AppConstants.themeKey);
      if (themeString != null) {
        _themeMode = ThemeMode.values.firstWhere(
          (mode) => mode.name == themeString,
          orElse: () => ThemeMode.system,
        );
      }

      // Load locale - find matching locale from supported locales
      final languageCode = _storageService.getString(AppConstants.languageKey);
      if (languageCode != null) {
        // Find the supported locale that matches the stored language code
        final matchingLocale = AppConstants.supportedLocales.firstWhere(
          (locale) => locale.languageCode == languageCode,
          orElse: () => AppConstants.supportedLocales.first,
        );
        _locale = matchingLocale;
      }

      // Load currency
      final currencyCode = _storageService.getString(AppConstants.currencyKey);
      if (currencyCode != null) {
        _currency = currencyCode;
      }

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing app settings: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Change theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode != mode) {
      _themeMode = mode;
      await _storageService.setString(AppConstants.themeKey, mode.name);
      notifyListeners();
    }
  }

  // Change locale
  Future<void> setLocale(Locale locale) async {
    if (_locale != locale) {
      _locale = locale;
      await _storageService.setString(
        AppConstants.languageKey,
        locale.languageCode,
      );
      notifyListeners();
    }
  }

  // Change currency
  Future<void> setCurrency(String currency) async {
    if (_currency != currency) {
      _currency = currency;
      await _storageService.setString(AppConstants.currencyKey, currency);
      notifyListeners();
    }
  }

  // Toggle theme mode between light and dark
  Future<void> toggleTheme() async {
    final newMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    await setThemeMode(newMode);
  }

  // Get supported locales from AppConstants
  List<Locale> getSupportedLocales() {
    return AppConstants.supportedLocales;
  }

  // Get theme mode display name
  String getThemeModeDisplayName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  // Get locale display name
  String getLocaleDisplayName(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'my':
        return 'Myanmar';
      default:
        return locale.languageCode.toUpperCase();
    }
  }
}
