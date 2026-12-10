import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_language.dart';
import '../../domain/entities/expense.dart';
import '../cubit/expenses_cubit.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  static const colors = [
    Color(0xFF397C83),
    Color(0xFFE99A55),
    Color(0xFF8875C7),
    Color(0xFF59A887),
    Color(0xFFE57967),
    Color(0xFF6F9ED0),
    Color(0xFFC979A7),
    Color(0xFFB2A54A),
  ];

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final expenses = context
        .watch<ExpensesCubit>()
        .state
        .expenses
        .where((e) => e.type == ExpenseType.expense);
    final totals = <String, double>{};
    for (final e in expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    return Scaffold(
      appBar: AppBar(title: Text(ar ? 'ملخص الإنفاق' : 'Spending insights')),
      body: entries.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.pie_chart_outline_rounded,
              size: 56,
              color: Color(0xFF397C83),
            ),
            const SizedBox(height: 12),
            Text(
              ar
                  ? 'أضف مصروفاً لعرض الإحصائيات'
                  : 'Add expenses to see your insights',
            ),
          ],
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ar ? 'إجمالي المصروفات' : 'Total expenses',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _Money(
                    value: total,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF365B78),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    ar
                        ? 'توزيع المصروفات حسب التصنيف'
                        : 'Breakdown by category',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 42,
                sections: [
                  for (var i = 0; i < entries.length; i++)
                    PieChartSectionData(
                      value: entries[i].value,
                      color: colors[i % colors.length],
                      radius: 70,
                      title: (entries[i].value / total * 100)
                          .toStringAsFixed(0) +
                          '%',
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            ar ? 'التصنيفات' : 'Categories',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < entries.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 8,
                  backgroundColor: colors[i % colors.length],
                ),
                title: Text(entries[i].key),
                subtitle: Text(
                  (entries[i].value / total * 100).toStringAsFixed(0) +
                      (ar ? '٪ من الإنفاق' : '% of spending'),
                ),
                trailing: _Money(
                  value: entries[i].value,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Money extends StatelessWidget {
  final double value;
  final TextStyle? style;
  const _Money({required this.value, this.style});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: egpExchangeRate,
      builder: (context, rate, _) => ValueListenableBuilder<String>(
        valueListenable: selectedCurrency,
        builder: (context, code, _) => Text(
          (value * rate).toStringAsFixed(2) + ' ' + code,
          textDirection: TextDirection.ltr,
          style: style,
        ),
      ),
    );
  }
}