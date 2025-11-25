import 'package:flutter/material.dart';
import '../models/transaction.dart';
import 'form_input.dart';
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
      // TODO: Implement category creation with new API structure
      // For now, just add locally
      widget.onAddCategory(categoryName);
      _categoryController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Category "$categoryName" added successfully'),
          backgroundColor: Theme.of(context).primaryColor,
          duration: const Duration(seconds: 2),
        ),
      );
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

  @override
  void initState() {
    super.initState();
    _loadInitialCategories();
  }

  Future<void> _loadInitialCategories() async {
    // TODO: Load categories from new API structure
    // For now, use empty lists - categories will be managed locally
    if (mounted) {
      setState(() {
        _customIncomeCategories = [];
        _customExpenseCategories = [];
      });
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
