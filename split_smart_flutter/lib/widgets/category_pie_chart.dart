import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:split_smart_client/split_smart_client.dart';

import '../services/split_calculator.dart';

class _CategoryTotal {
  const _CategoryTotal({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;
}

/// A compact, theme-aware donut chart that groups expenses by category.
class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({
    super.key,
    required this.expenses,
    this.activeGroupId,
  });

  final List<Expense> expenses;
  final int? activeGroupId;

  static const _categoryColors = <String, Color>{
    'Stay': Color(0xFFA78BFA),
    'Food': Color(0xFFF59E0B),
    'Travel': Color(0xFF38BDF8),
    'Other': Color(0xFF34D399),
  };

  static const _categoryIcons = <String, IconData>{
    'Stay': Icons.home_rounded,
    'Food': Icons.restaurant_rounded,
    'Travel': Icons.directions_car_rounded,
    'Other': Icons.receipt_long_rounded,
  };

  String _categoryForTitle(String title) {
    final t = title.toLowerCase();
    if (t.contains('food') ||
        t.contains('dinner') ||
        t.contains('lunch') ||
        t.contains('breakfast') ||
        t.contains('cafe') ||
        t.contains('meal') ||
        t.contains('restaurant')) {
      return 'Food';
    }
    if (t.contains('cab') ||
        t.contains('uber') ||
        t.contains('fuel') ||
        t.contains('travel') ||
        t.contains('taxi') ||
        t.contains('bus') ||
        t.contains('train') ||
        t.contains('flight')) {
      return 'Travel';
    }
    if (t.contains('hotel') ||
        t.contains('room') ||
        t.contains('rent') ||
        t.contains('stay') ||
        t.contains('airbnb')) {
      return 'Stay';
    }
    return 'Other';
  }

  List<_CategoryTotal> _buildCategoryTotals() {
    final totals = <String, double>{};
    for (final expense in expenses) {
      if (activeGroupId != null && expense.groupId != activeGroupId) continue;
      if (SplitCalculator.isSettlementExpense(
        expense.title,
        expense.splitAmong,
      )) {
        continue;
      }
      final amount = SplitCalculator.roundCurrency(expense.amount);
      if (amount <= 0) continue;
      final category = _categoryForTitle(expense.title);
      totals[category] = SplitCalculator.roundCurrency(
        (totals[category] ?? 0) + amount,
      );
    }
    return _categoryColors.keys
        .map(
          (label) => _CategoryTotal(
            label: label,
            amount: SplitCalculator.roundCurrency(totals[label] ?? 0),
            color: _categoryColors[label]!,
            icon: _categoryIcons[label]!,
          ),
        )
        .where((item) => item.amount >= SplitCalculator.dustThreshold)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final totals = _buildCategoryTotals();
    final grandTotal = SplitCalculator.roundCurrency(
      totals.fold<double>(0, (sum, item) => sum + item.amount),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF0F172A,
            ).withValues(alpha: isDark ? 0.12 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.pie_chart_rounded,
                size: 18,
                color: isDark
                    ? const Color(0xFF5EEAD4)
                    : const Color(0xFF0F766E),
              ),
              const SizedBox(width: 8),
              Text(
                'Spending by Category',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (totals.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Text(
                'No spending to chart yet.',
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                ),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 32,
                      startDegreeOffset: -90,
                      sections: totals
                          .map(
                            (item) => PieChartSectionData(
                              value: item.amount,
                              color: item.color,
                              radius: 22,
                              showTitle: false,
                              borderSide: BorderSide(
                                color: theme.colorScheme.surface,
                                width: 2,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: totals.map((item) {
                      final percent = (item.amount / grandTotal * 100).round();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: item.color,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              item.icon,
                              size: 14,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              '$percent%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
