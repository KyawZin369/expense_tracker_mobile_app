import 'package:flutter/material.dart';
import 'package:income_expense_app/components/custom_app_bar.dart';
import 'package:income_expense_app/components/custom_dropdown.dart';
import 'package:provider/provider.dart';
import '../providers/app_settings_provider.dart';
import '../providers/auth_provider.dart';
import '../core/constants/app_constants.dart';
import '../models/transaction.dart';
import '../components/category_creation_card.dart';
import '../components/form_input.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Temporary storage for custom categories until they're integrated with a provider
  List<String> _customIncomeCategories = [];
  List<String> _customExpenseCategories = [];

  @override
  void initState() {
    super.initState();
    // TODO: Load categories from new API structure
  }

  void _addCategory(String category, TransactionType type) async {
    // TODO: Add category using new API structure
    if (type == TransactionType.income) {
      setState(() {
        _customIncomeCategories.add(category);
      });
    } else {
      setState(() {
        _customExpenseCategories.add(category);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Settings'),
      body: Consumer<AppSettingsProvider>(
        builder: (context, settings, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appearance',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ThemeDropdown(
                      value: settings.themeMode,
                      onChanged: (mode) {
                        if (mode != null) {
                          settings.setThemeMode(mode);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Currency & Region',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        CustomDropdown<String>(
                          items: AppConstants.availableCurrencies
                              .map(
                                (currency) => DropdownMenuItem<String>(
                                  value: currency,
                                  child: Text(currency),
                                ),
                              )
                              .toList(),
                          value: settings.currency,
                          onChanged: (currency) {
                            if (currency != null) {
                              settings.setCurrency(currency);
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        CustomDropdown<Locale>(
                          labelText: 'Language',
                          hintText: 'Select language',
                          value: settings.locale,
                          required: true,
                          enabled: true,
                          prefixIcon: const Icon(Icons.language_outlined),
                          items: AppConstants.supportedLocales.map((locale) {
                            return DropdownMenuItem<Locale>(
                              value: locale,
                              child: Row(
                                children: [
                                  Text(
                                    _getLanguageFlag(locale.languageCode),
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    _getLanguageDisplayName(
                                      locale.languageCode,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (locale) {
                            if (locale != null) {
                              settings.setLocale(locale);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Categories',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),

                // Income Categories Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: CategoryManager(
                      type: TransactionType.income,
                      customCategories: _customIncomeCategories,
                      onAddCategory: (category) {
                        _addCategory(category, TransactionType.income);
                      },
                      onRemoveCategory: (category) {
                        setState(() {
                          _customIncomeCategories.remove(category);
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Expense Categories Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: CategoryManager(
                      type: TransactionType.expense,
                      customCategories: _customExpenseCategories,
                      onAddCategory: (category) {
                        _addCategory(category, TransactionType.expense);
                      },
                      onRemoveCategory: (category) {
                        setState(() {
                          _customExpenseCategories.remove(category);
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Account',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text('Logout'),
                        subtitle: const Text('Sign out of your account'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () async {
                          final shouldLogout = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Logout'),
                              content: const Text(
                                  'Are you sure you want to logout?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  style: TextButton.styleFrom(
                                      foregroundColor: Colors.red),
                                  child: const Text('Logout'),
                                ),
                              ],
                            ),
                          );

                          if (shouldLogout == true) {
                            await authProvider.logout();
                            if (context.mounted) {
                              Navigator.of(context)
                                  .pushReplacementNamed('/login');
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // App Information
                const Text(
                  'About',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('App Version'),
                        subtitle: Text(AppConstants.appVersion),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            AppConstants.appVersion,
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.apps),
                        title: const Text('App Name'),
                        subtitle: Text(AppConstants.appName),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getLanguageFlag(String languageCode) {
    switch (languageCode) {
      case 'en':
        return '🇺🇸';
      case 'my':
        return '🇲🇲';
      default:
        return '🌐';
    }
  }

  String _getLanguageDisplayName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'my':
        return 'Myanmar (မြန်မာ)';
      default:
        return languageCode.toUpperCase();
    }
  }
}
