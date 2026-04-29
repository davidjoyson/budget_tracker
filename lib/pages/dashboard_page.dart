import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../services/settings_service.dart';
import '../models/transaction_model.dart';
import 'transactions_page.dart';
import 'budget_page.dart';
import 'settings_page.dart';
import 'add_transaction_page.dart';
import 'dashboard_view.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final LocalStorageService _db = LocalStorageService();
  final SettingsService _settings = SettingsService();

  List<BudgetTransaction> transactions = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    transactions = _db.getTransactions();
    _applyRecurringTransactions();
  }

  void refresh() {
    setState(() {
      transactions = _db.getTransactions();
    });
  }

  void _applyRecurringTransactions() async {
    final now = DateTime.now();
    final lastRun = _settings.box.get('lastRecurringRun');

    // Only run once per month
    if (lastRun != null &&
        lastRun.month == now.month &&
        lastRun.year == now.year) return;

    for (var r in _settings.recurring) {
      final t = BudgetTransaction.fromMap(r);

      await _db.addTransaction(
        BudgetTransaction(
          id: t.id,
          amount: t.amount,
          type: t.type,
          category: t.category,
          date: DateTime.now(),
          notes: t.notes,
        ),
      );
    }

    _settings.box.put('lastRecurringRun', now);
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardView(transactions: transactions, refresh: refresh),
      TransactionsPage(transactions: transactions, refresh: refresh),
      BudgetPage(transactions: transactions),
      const SettingsPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          NavigationDestination(
            icon: Icon(Icons.list),
            label: "Transactions",
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart),
            label: "Budget",
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final newTransaction = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionPage(),
            ),
          );

          if (newTransaction != null) {
            await _db.addTransaction(newTransaction);
            refresh();
          }
        },
      ),
    );
  }
}
