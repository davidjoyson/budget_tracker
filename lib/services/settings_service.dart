import 'package:hive_flutter/hive_flutter.dart';

class SettingsService {
  final Box box = Hive.box('settings');

  // Theme: light, dark, system
  String get theme => box.get('theme', defaultValue: 'system');
  Future<void> setTheme(String value) async => box.put('theme', value);

  // Currency: €, $, £
  String get currency => box.get('currency', defaultValue: '€');
  Future<void> setCurrency(String value) async => box.put('currency', value);

  // Default category
  String get defaultCategory =>
      box.get('defaultCategory', defaultValue: 'General');
  Future<void> setDefaultCategory(String value) async =>
      box.put('defaultCategory', value);

  // Monthly budget
  double get monthlyBudget => box.get('monthlyBudget', defaultValue: 0.0);
  Future<void> setMonthlyBudget(double value) async =>
      box.put('monthlyBudget', value);

  // Recurring transactions list (SAFE VERSION)
  List<Map<String, dynamic>> get recurring {
    final raw = box.get('recurring', defaultValue: []);

    if (raw is! List) return [];

    return raw
        .where((e) => e is Map) // keep only maps
        .map((e) => Map<String, dynamic>.from(e as Map)) // convert safely
        .toList();
  }

  Future<void> addRecurring(Map<String, dynamic> t) async {
    final list = recurring; // getter, not function
    list.add(t);
    await box.put('recurring', list);
  }

  Future<void> removeRecurring(int index) async {
    final list = recurring; // getter, not function
    list.removeAt(index);
    await box.put('recurring', list);
  }
}
