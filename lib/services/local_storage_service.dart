import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';

class LocalStorageService {
  final Box box = Hive.box('transactions');

  List<BudgetTransaction> getTransactions() {
    return box.values
        .map((map) => BudgetTransaction.fromMap(Map<String, dynamic>.from(map)))
        .toList();
  }

  Future<void> addTransaction(BudgetTransaction t) async {
    await box.put(t.id, t.toMap());
  }

  Future<void> updateTransaction(BudgetTransaction t) async {
    await box.put(t.id, t.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await box.delete(id);
  }
}
