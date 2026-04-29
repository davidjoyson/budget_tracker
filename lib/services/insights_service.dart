import '../models/transaction_model.dart';

class InsightsService {
  final List<BudgetTransaction> transactions;

  InsightsService(this.transactions);

  double _sumForMonth(int month, int year) {
    return transactions
        .where((t) =>
            t.type == 'expense' &&
            t.date.month == month &&
            t.date.year == year)
        .fold(0, (sum, t) => sum + t.amount);
  }

  String biggestCategoryThisMonth() {
    final now = DateTime.now();
    final Map<String, double> totals = {};

    for (var t in transactions) {
      if (t.type == 'expense' &&
          t.date.month == now.month &&
          t.date.year == now.year) {
        totals[t.category] = (totals[t.category] ?? 0) + t.amount;
      }
    }

    if (totals.isEmpty) return "No spending yet this month";

    final biggest = totals.entries.reduce((a, b) => a.value > b.value ? a : b);
    return "Your biggest category this month is ${biggest.key} (€${biggest.value.toStringAsFixed(2)}).";
  }

  String monthOverMonthChange() {
    final now = DateTime.now();
    final thisMonth = _sumForMonth(now.month, now.year);
    final lastMonth = _sumForMonth(
      now.month == 1 ? 12 : now.month - 1,
      now.month == 1 ? now.year - 1 : now.year,
    );

    if (lastMonth == 0 && thisMonth == 0) {
      return "No spending recorded for the last two months.";
    }

    if (lastMonth == 0) {
      return "You started spending this month (€${thisMonth.toStringAsFixed(2)}).";
    }

    final diff = thisMonth - lastMonth;
    final percent = (diff / lastMonth) * 100;

    if (diff > 0) {
      return "Your spending increased by ${percent.toStringAsFixed(1)}% compared to last month.";
    } else if (diff < 0) {
      return "Your spending decreased by ${percent.abs().toStringAsFixed(1)}% compared to last month.";
    } else {
      return "Your spending is exactly the same as last month.";
    }
  }

  String dailyAverage() {
    final now = DateTime.now();
    final thisMonth = _sumForMonth(now.month, now.year);

    final days = now.day;
    final avg = thisMonth / days;

    return "Your average daily spending this month is €${avg.toStringAsFixed(2)}.";
  }

  List<String> generateInsights() {
    return [
      biggestCategoryThisMonth(),
      monthOverMonthChange(),
      dailyAverage(),
    ];
  }
}
