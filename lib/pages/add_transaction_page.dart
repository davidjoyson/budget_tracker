import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../services/local_storage_service.dart';

class AddTransactionPage extends StatefulWidget {
  final BudgetTransaction? editTransaction;

  const AddTransactionPage({super.key, this.editTransaction});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final amountController = TextEditingController();
  final notesController = TextEditingController();

  String type = 'expense';
  String category = 'General';

  @override
  void initState() {
    super.initState();

    if (widget.editTransaction != null) {
      final t = widget.editTransaction!;
      amountController.text = t.amount.toString();
      notesController.text = t.notes;
      type = t.type;
      category = t.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editTransaction == null
              ? "Add Transaction"
              : "Edit Transaction",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField(
              value: type,
              items: const [
                DropdownMenuItem(value: 'income', child: Text("Income")),
                DropdownMenuItem(value: 'expense', child: Text("Expense")),
              ],
              onChanged: (v) => setState(() => type = v!),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField(
              value: category,
              items: const [
                DropdownMenuItem(value: 'General', child: Text("General")),
                DropdownMenuItem(value: 'Food', child: Text("Food")),
                DropdownMenuItem(value: 'Bills', child: Text("Bills")),
                DropdownMenuItem(value: 'Shopping', child: Text("Shopping")),
                DropdownMenuItem(
                  value: 'Entertainment',
                  child: Text("Entertainment"),
                ),
                DropdownMenuItem(value: 'Groceries', child: Text("Groceries")),
              ],
              onChanged: (v) => setState(() => category = v!),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: "Notes"),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                final transaction = BudgetTransaction(
                  id: widget.editTransaction?.id ?? const Uuid().v4(),
                  amount: double.parse(amountController.text),
                  type: type,
                  category: category,
                  date: DateTime.now(),
                  notes: notesController.text,
                );

                Navigator.pop(context, transaction);
              },
              child: Text(widget.editTransaction == null ? "Save" : "Update"),
            ),
          ],
        ),
      ),
    );
  }
}
