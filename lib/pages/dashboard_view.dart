import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction_model.dart';
import '../widgets/monthly_line_chart.dart';
import '../services/insights_service.dart';
import '../widgets/insights_widget.dart';

class DashboardView extends StatelessWidget {
  final List<BudgetTransaction> transactions;
  final VoidCallback refresh;

  const DashboardView({
    super.key,
    required this.transactions,
    required this.refresh,
  });

  double get totalIncome => transactions
      .where((t) => t.type == 'income')
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpenses => transactions
      .where((t) => t.type == 'expense')
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpenses;

  List<PieChartSectionData> _buildPieSections() {
    final expenseTransactions =
        transactions.where((t) => t.type == 'expense').toList();

    if (expenseTransactions.isEmpty) {
      return [
        PieChartSectionData(
          value: 1,
          color: Colors.grey.shade300,
          title: "No data",
          radius: 45,
        )
      ];
    }

    final categoryTotals = <String, double>{};

    for (var t in expenseTransactions) {
      categoryTotals[t.category] =
          (categoryTotals[t.category] ?? 0) + t.amount;
    }

    final colors = [
      Colors.blue,
      Colors.red,
      Colors.orange,
      Colors.purple,
      Colors.green,
      Colors.teal,
    ];

    int i = 0;

    return categoryTotals.entries.map((entry) {
      final color = colors[i % colors.length];
      i++;

      return PieChartSectionData(
        value: entry.value,
        color: color,
        title: entry.key,
        radius: 55,
      );
    }).toList();
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final insights = InsightsService(transactions).generateInsights();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InsightsWidget(insights: insights),  
          _buildStatCard(
            icon: Icons.account_balance_wallet,
            label: "Balance",
            value: "€${balance.toStringAsFixed(2)}",
            color: Colors.green,
          ),
          _buildStatCard(
            icon: Icons.arrow_downward,
            label: "Income",
            value: "€${totalIncome.toStringAsFixed(2)}",
            color: Colors.blue,
          ),
          _buildStatCard(
            icon: Icons.arrow_upward,
            label: "Expenses",
            value: "€${totalExpenses.toStringAsFixed(2)}",
            color: Colors.red,
          ),

          const SizedBox(height: 20),

          const Text(
            "Spending by Category",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Theme.of(context).colorScheme.surface,
            ),
            child: SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: _buildPieSections(),
                  centerSpaceRadius: 40,
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            "Monthly Spending Trend",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          // FIXED LINE CHART
          MonthlyLineChart(transactions: transactions),
        ],
      ),
    );
  }
}
