import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class BudgetPage extends StatelessWidget {
  final List<BudgetTransaction> transactions;

  const BudgetPage({super.key, required this.transactions});

  double _monthlyExpenses(int month, int year) {
    return transactions
        .where((t) =>
            t.type == 'expense' &&
            t.date.month == month &&
            t.date.year == year)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double _yearlyExpenses(int year) {
    return transactions
        .where((t) => t.type == 'expense' && t.date.year == year)
        .fold(0, (sum, t) => sum + t.amount);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final thisMonth = _monthlyExpenses(now.month, now.year);
    final thisYear = _yearlyExpenses(now.year);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Budget Overview"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: const Text("This Month's Expenses"),
                subtitle: Text("€${thisMonth.toStringAsFixed(2)}"),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text("This Year's Expenses"),
                subtitle: Text("€${thisYear.toStringAsFixed(2)}"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
