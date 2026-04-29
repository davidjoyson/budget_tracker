import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class MonthlyLineChart extends StatelessWidget {
  final List<BudgetTransaction> transactions;

  const MonthlyLineChart({super.key, required this.transactions});

  List<double> _calculateMonthlyTotals() {
    final now = DateTime.now();
    List<double> totals = List.filled(12, 0);

    for (var t in transactions) {
      if (t.type == 'expense') {
        int diff = (now.year - t.date.year) * 12 + (now.month - t.date.month);
        if (diff >= 0 && diff < 12) {
          totals[11 - diff] += t.amount;
        }
      }
    }

    return totals;
  }

  @override
  Widget build(BuildContext context) {
    final totals = _calculateMonthlyTotals();

    // Prevent crash: ensure maxY is never 0
    double maxY = totals.reduce((a, b) => a > b ? a : b);
    if (maxY == 0) maxY = 10; // fallback so interval is never 0

    // Prevent crash: ensure interval is never 0
    double interval = maxY / 4;
    if (interval == 0) interval = 1;

    return SizedBox(
      height: 260,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: 11,
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: true),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  const months = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"];
                  return Text(months[value.toInt()]);
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: interval,
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (int i = 0; i < 12; i++)
                  FlSpot(i.toDouble(), totals[i]),
              ],
              isCurved: true,
              color: Colors.red,
              barWidth: 3,
              dotData: FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }
}
