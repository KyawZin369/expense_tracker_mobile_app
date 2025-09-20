import 'package:flutter/material.dart';
import '../models/transaction.dart';
import 'form_input.dart';
import '../api/get/get_category.dart';
import '../api/post/post_category.dart';
import '../services/api_service.dart';

class CategoryManager extends StatefulWidget {
  final TransactionType type;
  final List<String> customCategories;
  final Function(String) onAddCategory;
  final Function(String)? onRemoveCategory;
  final bool showRemoveOption;

  const CategoryManager({
    super.key,
    required this.type,
    required this.customCategories,
    required this.onAddCategory,
    this.onRemoveCategory,
    this.showRemoveOption = true,
  });

  @override
  State<CategoryManager> createState() => _CategoryManagerState();
}

class _CategoryManagerState extends State<CategoryManager> {
  final TextEditingController _categoryController = TextEditingController();
  List<String> _customIncomeCategories = [];
  List<String> _customExpenseCategories = [];
  bool _isLoading = false; // Add loading state

  Future<void> _addCategory() async {
    final categoryName = _categoryController.text.trim();

    if (categoryName.isEmpty) {
      return;
    }

    // Check if category already exists locally
    if (widget.customCategories.contains(categoryName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Category "$categoryName" already exists'),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    // Set loading state
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await PostCategoryApi().createCategory(
        name: categoryName,
        type: widget.type == TransactionType.income ? 'income' : 'expense',
        description: '', // Optional description
        icon: '', // Optional icon
      );

      // Check if API response indicates success
      if (response['status'] == 'success') {
        // Success - add category and show success message
        widget.onAddCategory(categoryName);
        _categoryController.clear();

        // Extract message from API response
        String successMessage =
            response['message'] ?? 'Category created successfully';

        // Optionally, you can also show category details from the data field
        String? categoryId = response['data']?['id']?.toString();
        if (categoryId != null) {
          successMessage += ' (ID: $categoryId)';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: Theme.of(context).primaryColor,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'View',
              textColor: Colors.white,
              onPressed: () {
                // Could show category details if needed
                print('Category data: ${response['data']}');
              },
            ),
          ),
        );

        // Refresh the categories list from API
        _refreshCategories();
      } else {
        // API returned error status
        String errorMessage =
            response['message'] ?? 'Failed to create category';
        throw ApiException(errorMessage);
      }
    } catch (e) {
      // API call failed - show error message
      String errorMessage = 'Failed to add category';

      // Try to extract meaningful error message
      if (e is ApiException) {
        errorMessage = e.message;
      } else if (e.toString().contains('ApiException:')) {
        errorMessage = e.toString().replaceFirst('ApiException: ', '');
      } else if (e.toString().contains('Failed to create category:')) {
        errorMessage = e.toString().replaceFirst(
          'Failed to create category: ',
          '',
        );
      } else {
        errorMessage = 'Network error. Please try again.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: () => _addCategory(),
          ),
        ),
      );
    } finally {
      // Clear loading state
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshCategories() async {
    try {
      final incomeCategories = await GetCategoryApi().getAllCategories(
        "income",
      );
      final expenseCategories = await GetCategoryApi().getAllCategories(
        "expense",
      );

      setState(() {
        _customIncomeCategories = incomeCategories
            .map((e) => e['name'] as String)
            .toList();
        _customExpenseCategories = expenseCategories
            .map((e) => e['name'] as String)
            .toList();
      });
    } catch (e) {
      // Handle refresh error with user notification
      String errorMessage = 'Failed to load categories';

      if (e is ApiException) {
        errorMessage = e.message;
      } else if (e.toString().contains('Failed to get categories:')) {
        errorMessage = e.toString().replaceFirst(
          'Failed to get categories: ',
          '',
        );
      }

      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _refreshCategories(),
            ),
          ),
        );
      }

      print('Failed to refresh categories: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadInitialCategories();
  }

  Future<void> _loadInitialCategories() async {
    try {
      final incomeCategories = await GetCategoryApi().getAllCategories(
        "income",
      );
      final expenseCategories = await GetCategoryApi().getAllCategories(
        "expense",
      );

      if (mounted) {
        setState(() {
          _customIncomeCategories = incomeCategories
              .map((e) => e['name'] as String)
              .toList();
          _customExpenseCategories = expenseCategories
              .map((e) => e['name'] as String)
              .toList();
        });
      }
    } catch (e) {
      // Handle initial load error
      String errorMessage = 'Failed to load initial categories';

      if (e is ApiException) {
        errorMessage = e.message;
      } else if (e.toString().contains('Failed to get categories:')) {
        errorMessage = e.toString().replaceFirst(
          'Failed to get categories: ',
          '',
        );
      }

      print('Failed to load initial categories: $e');

      // Show error message to user after a short delay to ensure widget is mounted
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: Theme.of(context).colorScheme.error,
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: () => _loadInitialCategories(),
                ),
              ),
            );
          }
        });
      }
    }
  }

  List<String> get _defaultCategories {
    return widget.type == TransactionType.income
        ? _customIncomeCategories
        : _customExpenseCategories;
  }

  @override
  void dispose() {
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${widget.type == TransactionType.income ? 'Income' : 'Expense'} Categories',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),

        // Add new category input
        InputWithButton(
          labelText: 'Add New Category',
          hintText: 'Enter category name',
          controller: _categoryController,
          buttonText: _isLoading ? 'Adding...' : 'Add',
          buttonIcon: _isLoading ? null : Icons.add,
          onButtonPressed: _isLoading
              ? null
              : _addCategory, // Disable when loading
          validator: (value) {
            if (value != null && value.trim().isNotEmpty) {
              final allCategories = [
                ..._defaultCategories,
                ...widget.customCategories,
              ];
              if (allCategories.contains(value.trim())) {
                return 'Category already exists';
              }
            }
            return null;
          },
        ),
        const SizedBox(height: 24),

        if (widget.customCategories.isNotEmpty) ...[
          Row(
            children: [
              Text(
                'Categories',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.customCategories.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.customCategories.map((category) {
              return Chip(
                label: Text(category),
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.secondary.withOpacity(0.1),
                labelStyle: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w500,
                ),
                deleteIcon: widget.showRemoveOption
                    ? Icon(
                        Icons.close,
                        size: 18,
                        color: Theme.of(context).colorScheme.error,
                      )
                    : null,
                onDeleted:
                    widget.showRemoveOption && widget.onRemoveCategory != null
                    ? () => _showRemoveDialog(category)
                    : null,
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.secondary.withOpacity(0.3),
                ),
              );
            }).toList(),
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 32,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  'No custom categories yet',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add your first custom category above',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _showRemoveDialog(String category) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Remove Category'),
          content: Text('Are you sure you want to remove "$category"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                widget.onRemoveCategory?.call(category);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Category "$category" removed'),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }
}
