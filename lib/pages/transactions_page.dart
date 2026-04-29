import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/local_storage_service.dart';
import 'add_transaction_page.dart';

class TransactionsPage extends StatelessWidget {
  final List<BudgetTransaction> transactions;
  final VoidCallback refresh;

  const TransactionsPage({
    super.key,
    required this.transactions,
    required this.refresh,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Transactions")),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final t = transactions[index];

          return Card(
            child: ListTile(
              title: Text(
                "€${t.amount.toStringAsFixed(2)}",
                style: TextStyle(
                  color: t.type == 'income' ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text("${t.category} • ${t.notes}"),

              trailing: Text(
                "${t.date.day}/${t.date.month}/${t.date.year}",
                style: const TextStyle(color: Colors.grey),
              ),

              onTap: () async {
                final updated = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddTransactionPage(editTransaction: t),
                  ),
                );

                if (updated != null) {
                  await LocalStorageService().updateTransaction(updated);
                  refresh();
                }
              },

              onLongPress: () async {
                await LocalStorageService().deleteTransaction(t.id);
                refresh();
              },
            ),
          );
        },
      ),
    );
  }
}
