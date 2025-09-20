import 'package:flutter/material.dart';
import 'package:income_expense_app/components/custom_app_bar.dart';
import 'package:income_expense_app/core/constants/app_constants.dart';
import 'package:income_expense_app/models/transaction.dart';
import 'package:income_expense_app/screens/add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  final bool showBackButton;

  const TransactionsScreen({super.key, this.showBackButton = false});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final List<Transaction> sampleTransactions = [
    Transaction(
      id: 'sample1',
      amount: 2500.0,
      description: 'Monthly Salary',
      category: 'Salary',
      date: DateTime.now().subtract(const Duration(days: 1)),
      type: TransactionType.income,
    ),
    Transaction(
      id: 'sample2',
      amount: 50.0,
      description: 'Grocery Shopping',
      category: 'Food',
      date: DateTime.now().subtract(const Duration(days: 2)),
      type: TransactionType.expense,
    ),
    Transaction(
      id: 'sample3',
      amount: 25.0,
      description: 'Coffee',
      category: 'Food',
      date: DateTime.now().subtract(const Duration(days: 3)),
      type: TransactionType.expense,
    ),
    Transaction(
      id: 'sample1',
      amount: 2500.0,
      description: 'Monthly Salary',
      category: 'Salary',
      date: DateTime.now().subtract(const Duration(days: 1)),
      type: TransactionType.income,
    ),
    Transaction(
      id: 'sample2',
      amount: 50.0,
      description: 'Grocery Shopping',
      category: 'Food',
      date: DateTime.now().subtract(const Duration(days: 2)),
      type: TransactionType.expense,
    ),
    Transaction(
      id: 'sample3',
      amount: 25.0,
      description: 'Coffee',
      category: 'Food',
      date: DateTime.now().subtract(const Duration(days: 3)),
      type: TransactionType.expense,
    ),
    Transaction(
      id: 'sample1',
      amount: 2500.0,
      description: 'Monthly Salary',
      category: 'Salary',
      date: DateTime.now().subtract(const Duration(days: 1)),
      type: TransactionType.income,
    ),
    Transaction(
      id: 'sample2',
      amount: 50.0,
      description: 'Grocery Shopping',
      category: 'Food',
      date: DateTime.now().subtract(const Duration(days: 2)),
      type: TransactionType.expense,
    ),
    Transaction(
      id: 'sample3',
      amount: 25.0,
      description: 'Coffee',
      category: 'Food',
      date: DateTime.now().subtract(const Duration(days: 3)),
      type: TransactionType.expense,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final recentTransactions = sampleTransactions.take(5).toList();
    return Scaffold(
      appBar: widget.showBackButton
          ? const SimpleAppBar(title: 'Transactions')
          : const CustomAppBar(title: 'Transactions'),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transactions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (recentTransactions.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No transactions yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Start by adding your first transaction',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentTransactions.length,
                itemBuilder: (context, index) {
                  final transaction = recentTransactions[index];
                  return _buildTransactionTile(context, transaction);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTile(BuildContext context, Transaction transaction) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(
            isIncome ? Icons.trending_up : Icons.trending_down,
            color: color,
          ),
        ),
        title: Text(
          transaction.description,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '${transaction.category} • ${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}\$${transaction.amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        onTap: () {
          // Navigate to transaction details
        },
      ),
    );
  }
}
