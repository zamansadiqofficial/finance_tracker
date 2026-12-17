import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_pages.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../controllers/transaction_controller.dart';
import '../data/models/transaction_model.dart';
import '../utils/formatters.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';

class DashboardView extends GetView<TransactionController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.transactionForm),
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add transaction'),
      ),
      body: SafeArea(
        child: Obx(
          () => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _greeting(),
                const SizedBox(height: 22),
                _balanceCard(controller.balance),
                const SizedBox(height: 14),
                Row(
                  children: [
                    SummaryCard(
                      label: 'Income',
                      amount: controller.totalIncome,
                      icon: Icons.south_west_rounded,
                      tint: AppColors.green,
                    ),
                    const SizedBox(width: 12),
                    SummaryCard(
                      label: 'Expenses',
                      amount: controller.totalExpenses,
                      icon: Icons.north_east_rounded,
                      tint: AppColors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                const SectionHeader(title: 'Spending trend'),
                const SizedBox(height: 12),
                _monthlyChart(controller.transactions),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Recent transactions',
                  actionLabel: 'See all',
                  onAction: () => Get.toNamed(AppRoutes.transactions),
                ),
                const SizedBox(height: 8),
                if (controller.recentTransactions.isEmpty)
                  EmptyState(
                    title: 'Your activity starts here',
                    message: 'Add your first income or expense to see your money at a glance.',
                    icon: Icons.savings_outlined,
                    actionLabel: 'Add your first transaction',
                    onAction: () => Get.toNamed(AppRoutes.transactionForm),
                  )
                else
                  ...controller.recentTransactions.map(
                    (transaction) => TransactionTile(
                      transaction: transaction,
                      onTap: () => Get.toNamed(
                        AppRoutes.transactionForm,
                        arguments: transaction,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _greeting() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('PENNYWISE', style: AppTextStyles.caption),
              const SizedBox(height: 4),
              Text('$greeting 👋', style: AppTextStyles.heading),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.mint,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.account_balance_wallet_outlined,
            color: AppColors.green,
          ),
        ),
      ],
    );
  }

  Widget _balanceCard(double balance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.green, AppColors.greenDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Available balance',
                  style: TextStyle(color: Color(0xFFD4EEE2), fontSize: 13),
                ),
              ),
              Icon(
                Icons.more_horiz,
                color: AppColors.white.withValues(alpha: .8),
              ),
            ],
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(balance),
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(
                balance >= 0 ? Icons.trending_up : Icons.trending_down,
                color: const Color(0xFFB8E5CF),
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  balance >= 0
                      ? 'You’re doing great — keep it up'
                      : 'Expenses are higher than income',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD4EEE2),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthlyChart(List<FinanceTransaction> transactions) {
    final now = DateTime.now();
    final months = List.generate(
      6,
      (index) => DateTime(now.year, now.month - 5 + index),
    );
    final values = months.map((month) {
      return transactions
          .where(
            (transaction) =>
                !transaction.isIncome &&
                transaction.date.year == month.year &&
                transaction.date.month == month.month,
          )
          .fold<double>(0, (total, transaction) => total + transaction.amount);
    }).toList();
    final maxValue = values.fold<double>(
      0,
      (max, value) => value > max ? value : max,
    );
    return Container(
      height: 210,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 18, 18, 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: maxValue == 0
          ? const Center(
              child: Text(
                'Your monthly spending will appear here',
                style: AppTextStyles.caption,
              ),
            )
          : BarChart(
              BarChartData(
                maxY: maxValue * 1.25,
                minY: 0,
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(enabled: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= months.length) {
                          return const SizedBox.shrink();
                        }
                        const labels = [
                          'Jan',
                          'Feb',
                          'Mar',
                          'Apr',
                          'May',
                          'Jun',
                          'Jul',
                          'Aug',
                          'Sep',
                          'Oct',
                          'Nov',
                          'Dec',
                        ];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            labels[months[index].month - 1],
                            style: AppTextStyles.caption,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var index = 0; index < values.length; index++)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: values[index] == 0
                              ? maxValue * 0.025
                              : values[index],
                          width: 20,
                          borderRadius: BorderRadius.circular(7),
                          color: index == values.length - 1
                              ? AppColors.green
                              : AppColors.green.withValues(alpha: .2),
                        ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}
