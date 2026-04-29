import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../models/transaction_model.dart';
import 'add_transaction_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsService _settings = SettingsService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // THEME
          const Text("Theme", style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButton<String>(
            value: _settings.theme,
            items: const [
              DropdownMenuItem(value: 'light', child: Text("Light")),
              DropdownMenuItem(value: 'dark', child: Text("Dark")),
              DropdownMenuItem(value: 'system', child: Text("System")),
            ],
            onChanged: (v) {
              _settings.setTheme(v!);
              setState(() {});
            },
          ),

          const SizedBox(height: 20),

          // CURRENCY
          const Text("Currency", style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButton<String>(
            value: _settings.currency,
            items: const [
              DropdownMenuItem(value: '€', child: Text("Euro (€)")),
              DropdownMenuItem(value: '\$', child: Text("Dollar (\$)")),
              DropdownMenuItem(value: '£', child: Text("Pound (£)")),
            ],
            onChanged: (v) {
              _settings.setCurrency(v!);
              setState(() {});
            },
          ),

          const SizedBox(height: 20),

          // DEFAULT CATEGORY
          const Text("Default Category", style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButton<String>(
            value: _settings.defaultCategory,
            items: const [
              DropdownMenuItem(value: 'General', child: Text("General")),
              DropdownMenuItem(value: 'Food', child: Text("Food")),
              DropdownMenuItem(value: 'Bills', child: Text("Bills")),
              DropdownMenuItem(value: 'Shopping', child: Text("Shopping")),
              DropdownMenuItem(value: 'Transport', child: Text("Transport")),
              DropdownMenuItem(value: 'Entertainment', child: Text("Entertainment")),
              DropdownMenuItem(value: 'Groceries', child: Text("Groceries")),
            ],
            onChanged: (v) {
              _settings.setDefaultCategory(v!);
              setState(() {});
            },
          ),

          const SizedBox(height: 20),

          // MONTHLY BUDGET
          const Text("Monthly Budget", style: TextStyle(fontWeight: FontWeight.bold)),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Amount"),
            controller: TextEditingController(
              text: _settings.monthlyBudget.toString(),
            ),
            onSubmitted: (v) {
              _settings.setMonthlyBudget(double.tryParse(v) ?? 0);
            },
          ),

          const SizedBox(height: 30),

          // RECURRING TRANSACTIONS
          const Text("Recurring Transactions",
              style: TextStyle(fontWeight: FontWeight.bold)),
          ..._settings.recurring.asMap().entries.map((entry) {
            final index = entry.key;
            final map = entry.value;

            return Card(
              child: ListTile(
                title: Text("${map['category']} - ${map['amount']}"),
                subtitle: Text(map['notes']),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    _settings.removeRecurring(index);
                    setState(() {});
                  },
                ),
              ),
            );
          }),

          const SizedBox(height: 10),

          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text("Add Recurring Transaction"),
            onPressed: () async {
              final t = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddTransactionPage(),
                ),
              );

              if (t != null) {
                _settings.addRecurring(t.toMap());
                setState(() {});
              }
            },
          ),
        ],
      ),
    );
  }
}
