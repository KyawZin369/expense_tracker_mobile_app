import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../core/utils/currency_formatter.dart';

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Calculate total income
  double get totalIncome {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Calculate total expense
  double get totalExpense {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Calculate balance
  double get balance => totalIncome - totalExpense;

  // Get transactions by category
  List<Transaction> getTransactionsByCategory(String category) {
    return _transactions.where((t) => t.category == category).toList();
  }

  // Get transactions by type
  List<Transaction> getTransactionsByType(TransactionType type) {
    return _transactions.where((t) => t.type == type).toList();
  }

  // Get recent transactions
  List<Transaction> getRecentTransactions([int limit = 10]) {
    final sortedTransactions = [..._transactions];
    sortedTransactions.sort((a, b) => b.date.compareTo(a.date));
    return sortedTransactions.take(limit).toList();
  }

  // Initialize with dummy data
  Future<void> loadTransactions({
    String? category,
    TransactionType? type,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate loading delay
      await Future.delayed(const Duration(milliseconds: 500));

      // Generate dummy data if empty
      if (_transactions.isEmpty) {
        _transactions = _generateDummyTransactions();
      }

      // Apply filters if provided
      List<Transaction> filteredTransactions = _transactions;

      if (category != null) {
        filteredTransactions = filteredTransactions
            .where(
              (t) => t.category.toLowerCase().contains(category.toLowerCase()),
            )
            .toList();
      }

      if (type != null) {
        filteredTransactions = filteredTransactions
            .where((t) => t.type == type)
            .toList();
      }

      if (startDate != null) {
        filteredTransactions = filteredTransactions
            .where(
              (t) =>
                  t.date.isAfter(startDate.subtract(const Duration(days: 1))),
            )
            .toList();
      }

      if (endDate != null) {
        filteredTransactions = filteredTransactions
            .where((t) => t.date.isBefore(endDate.add(const Duration(days: 1))))
            .toList();
      }

      _transactions = filteredTransactions;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load transactions: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new transaction
  Future<void> addTransaction(Transaction transaction) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 300));

      _transactions.add(transaction);
      _transactions.sort(
        (a, b) => b.date.compareTo(a.date),
      ); // Sort by date desc

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to add transaction: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update transaction
  Future<void> updateTransaction(Transaction transaction) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 300));

      final index = _transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        _transactions[index] = transaction;
        _transactions.sort(
          (a, b) => b.date.compareTo(a.date),
        ); // Sort by date desc
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update transaction: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete transaction
  Future<void> deleteTransaction(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 300));

      _transactions.removeWhere((t) => t.id == id);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete transaction: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh data
  Future<void> refresh() async {
    await loadTransactions();
  }

  // Format transaction amount with currency
  String formatAmount(double amount, String currencyCode) {
    return CurrencyFormatter.formatAmount(amount, currencyCode);
  }

  // Get formatted total income
  String getFormattedTotalIncome(String currencyCode) {
    return CurrencyFormatter.formatAmount(totalIncome, currencyCode);
  }

  // Get formatted total expense
  String getFormattedTotalExpense(String currencyCode) {
    return CurrencyFormatter.formatAmount(totalExpense, currencyCode);
  }

  // Get formatted balance
  String getFormattedBalance(String currencyCode) {
    return CurrencyFormatter.formatAmount(balance, currencyCode);
  }

  // Generate dummy transactions
  List<Transaction> _generateDummyTransactions() {
    final now = DateTime.now();

    return [
      // Income transactions
      Transaction(
        id: '1',
        amount: 5000.0,
        description: 'Salary for December',
        category: 'Salary',
        date: now.subtract(const Duration(days: 2)),
        type: TransactionType.income,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Transaction(
        id: '2',
        amount: 1200.0,
        description: 'Freelance project payment',
        category: 'Freelance',
        date: now.subtract(const Duration(days: 5)),
        type: TransactionType.income,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      Transaction(
        id: '3',
        amount: 300.0,
        description: 'Investment dividend',
        category: 'Investment',
        date: now.subtract(const Duration(days: 7)),
        type: TransactionType.income,
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(days: 7)),
      ),

      // Expense transactions
      Transaction(
        id: '4',
        amount: 120.0,
        description: 'Grocery shopping',
        category: 'Food',
        date: now.subtract(const Duration(days: 1)),
        type: TransactionType.expense,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Transaction(
        id: '5',
        amount: 50.0,
        description: 'Gas station',
        category: 'Transportation',
        date: now.subtract(const Duration(days: 3)),
        type: TransactionType.expense,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      Transaction(
        id: '6',
        amount: 80.0,
        description: 'Movie night',
        category: 'Entertainment',
        date: now.subtract(const Duration(days: 4)),
        type: TransactionType.expense,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
      Transaction(
        id: '7',
        amount: 200.0,
        description: 'Electricity bill',
        category: 'Bills',
        date: now.subtract(const Duration(days: 6)),
        type: TransactionType.expense,
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 6)),
      ),
      Transaction(
        id: '8',
        amount: 150.0,
        description: 'New shirt',
        category: 'Shopping',
        date: now.subtract(const Duration(days: 8)),
        type: TransactionType.expense,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 8)),
      ),
      Transaction(
        id: '9',
        amount: 90.0,
        description: 'Doctor visit',
        category: 'Healthcare',
        date: now.subtract(const Duration(days: 10)),
        type: TransactionType.expense,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
      Transaction(
        id: '10',
        amount: 60.0,
        description: 'Online course',
        category: 'Education',
        date: now.subtract(const Duration(days: 12)),
        type: TransactionType.expense,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 12)),
      ),
    ];
  }
}
