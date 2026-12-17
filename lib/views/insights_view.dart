import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../controllers/transaction_controller.dart';
import '../utils/formatters.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/empty_state.dart';

class InsightsView extends GetView<TransactionController> {
  const InsightsView({super.key});

  static const _chartColors = [
    AppColors.green,
    AppColors.amber,
    AppColors.blue,
    AppColors.red,
    AppColors.purple,
    Color(0xFF61AFA6),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      body: SafeArea(
        child: Obx(() {
          final expenses = controller.transactions
              .where((transaction) => !transaction.isIncome)
              .toList();
          final categories = <String, double>{};
          for (final transaction in expenses) {
            categories.update(
              transaction.category,
              (total) => total + transaction.amount,
              ifAbsent: () => transaction.amount,
            );
          }
          final sorted = categories.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final total = sorted.fold<double>(
            0,
            (sum, entry) => sum + entry.value,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              const Text(
                'Understand your habits',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 4),
              const Text('Spending insights', style: AppTextStyles.heading),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expenses by category',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${expenses.length} '
                      '${expenses.length == 1 ? 'expense' : 'expenses'} across '
                      '${sorted.length} '
                      '${sorted.length == 1 ? 'category' : 'categories'}',
                      style: AppTextStyles.caption,
                    ),
                    if (sorted.isEmpty)
                      const EmptyState(
                        title: 'No spending to break down yet',
                        message: 'Your categories will show up when you add expenses.',
                        icon: Icons.pie_chart_outline,
                      )
                    else ...[
                      SizedBox(
                        height: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 54,
                                startDegreeOffset: -90,
                                sections: [
                                  for (
                                    var index = 0;
                                    index < sorted.length;
                                    index++
                                  )
                                    PieChartSectionData(
                                      value: sorted[index].value,
                                      color:
                                          _chartColors[index %
                                              _chartColors.length],
                                      radius: 34,
                                      showTitle: false,
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'TOTAL',
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    formatMoney(total),
                                    style: AppTextStyles.title,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      for (var index = 0; index < sorted.length; index++)
                        _CategoryRow(
                          category: sorted[index].key,
                          amount: sorted[index].value,
                          total: total,
                          color: _chartColors[index % _chartColors.length],
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _InsightNote(
                message: expenses.isEmpty
                    ? 'Add an expense to start learning where your money goes.'
                    : 'You’ve tracked ${expenses.length} '
                          '${expenses.length == 1 ? 'expense' : 'expenses'}. '
                          'Small, consistent check-ins can make a big difference.',
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.total,
    required this.color,
  });

  final String category;
  final double amount;
  final double total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final share = total == 0 ? 0 : amount / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(category, style: AppTextStyles.body)),
          Text('${(share * 100).round()}%', style: AppTextStyles.caption),
          const SizedBox(width: 12),
          Text(formatMoney(amount), style: AppTextStyles.body),
        ],
      ),
    );
  }
}

class _InsightNote extends StatelessWidget {
  const _InsightNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline_rounded, color: AppColors.green),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.greenDark,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
