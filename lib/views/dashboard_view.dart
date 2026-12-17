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
                _SpendingTrendChart(transactions: controller.transactions),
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
              Text(
                'FinTrack',
                style: AppTextStyles.heading.copyWith(
                  fontSize: 16,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$greeting 👋',
                style: AppTextStyles.heading.copyWith(fontSize: 20),
              ),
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
}

enum _ChartRange { day, week, month }

extension on _ChartRange {
  String get label => switch (this) {
    _ChartRange.day => 'Day',
    _ChartRange.week => 'Week',
    _ChartRange.month => 'Month',
  };

  String get periodLabel => switch (this) {
    _ChartRange.day => 'TODAY',
    _ChartRange.week => 'THIS WEEK',
    _ChartRange.month => 'THIS MONTH',
  };
}

class _SpendingTrendChart extends StatefulWidget {
  const _SpendingTrendChart({required this.transactions});

  final List<FinanceTransaction> transactions;

  @override
  State<_SpendingTrendChart> createState() => _SpendingTrendChartState();
}

class _SpendingTrendChartState extends State<_SpendingTrendChart> {
  _ChartRange _range = _ChartRange.month;

  @override
  Widget build(BuildContext context) {
    final buckets = _buildBuckets(widget.transactions, _range);
    final total = buckets.fold<double>(0, (sum, bucket) => sum + bucket.amount);
    final maxAmount = buckets.fold<double>(
      0,
      (max, bucket) => bucket.amount > max ? bucket.amount : max,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: .035),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Spending trend', style: AppTextStyles.title),
                    const SizedBox(height: 6),
                    Text(
                      _range.periodLabel,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatMoney(total),
                      style: AppTextStyles.heading.copyWith(fontSize: 25),
                    ),
                  ],
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.mint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.stacked_bar_chart_rounded,
                  color: AppColors.green,
                  size: 21,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _rangeSelector(),
          const SizedBox(height: 14),
          if (total == 0)
            _emptyChart()
          else
            SizedBox(
              height: 190,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxAmount * 1.25,
                  alignment: BarChartAlignment.spaceAround,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.ink,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final bucket = buckets[group.x];
                        return BarTooltipItem(
                          '${_tooltipLabel(bucket.date)}\n'
                          '${formatMoney(bucket.amount)}',
                          const TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                        );
                      },
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxAmount / 3,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppColors.border.withValues(alpha: .8),
                      strokeWidth: 1,
                    ),
                  ),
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
                          if (value != index ||
                              index < 0 ||
                              index >= buckets.length ||
                              !_showAxisLabel(buckets[index].date)) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _axisLabel(buckets[index].date),
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var index = 0; index < buckets.length; index++)
                      BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: buckets[index].amount,
                            width: buckets.length > 10 ? 6 : 17,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                            gradient:
                                _isSameDay(buckets[index].date, DateTime.now())
                                ? const LinearGradient(
                                    colors: [
                                      AppColors.green,
                                      AppColors.greenDark,
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  )
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFFBFE4D1),
                                      Color(0xFF78BE9D),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                          ),
                        ],
                      ),
                  ],
                ),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
              ),
            ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Icon(Icons.circle, size: 7, color: AppColors.green),
              SizedBox(width: 7),
              Text('Expenses', style: AppTextStyles.caption),
              Spacer(),
              Expanded(
                child: Text(
                  'Tap a bar for details',
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rangeSelector() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final range in _ChartRange.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: _range == range,
                child: GestureDetector(
                  onTap: () => setState(() => _range = range),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _range == range
                          ? AppColors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: _range == range
                          ? [
                              BoxShadow(
                                color: AppColors.ink.withValues(alpha: .07),
                                blurRadius: 7,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        range.label,
                        style: TextStyle(
                          color: _range == range
                              ? AppColors.greenDark
                              : AppColors.muted,
                          fontSize: 12,
                          fontWeight: _range == range
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyChart() {
    return SizedBox(
      height: 190,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.show_chart_rounded,
              size: 30,
              color: AppColors.green,
            ),
            const SizedBox(height: 8),
            Text(
              _range == _ChartRange.day
                  ? 'No expenses today yet'
                  : _range == _ChartRange.week
                  ? 'No expenses this week yet'
                  : 'No expenses this month yet',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }

  List<_SpendingBucket> _buildBuckets(
    List<FinanceTransaction> transactions,
    _ChartRange range,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final buckets = switch (range) {
      _ChartRange.day => List.generate(
        24,
        (hour) => _SpendingBucket(
          date: DateTime(today.year, today.month, today.day, hour),
          amount: 0,
        ),
      ),
      _ChartRange.week => List.generate(
        7,
        (index) => _SpendingBucket(
          date: DateTime(
            today.year,
            today.month,
            today.day - today.weekday + 1 + index,
          ),
          amount: 0,
        ),
      ),
      _ChartRange.month => List.generate(
        DateTime(now.year, now.month + 1, 0).day,
        (index) => _SpendingBucket(
          date: DateTime(now.year, now.month, index + 1),
          amount: 0,
        ),
      ),
    };

    for (final transaction in transactions) {
      if (transaction.isIncome) continue;
      final date = transaction.date;
      final index = switch (range) {
        _ChartRange.day => _isSameDay(date, today) ? date.hour : -1,
        _ChartRange.week => _dayIndex(buckets, date),
        _ChartRange.month =>
          date.year == now.year && date.month == now.month ? date.day - 1 : -1,
      };
      if (index >= 0 && index < buckets.length) {
        buckets[index].amount += transaction.amount;
      }
    }
    return buckets;
  }

  int _dayIndex(List<_SpendingBucket> buckets, DateTime date) {
    for (var index = 0; index < buckets.length; index++) {
      if (_isSameDay(buckets[index].date, date)) return index;
    }
    return -1;
  }

  bool _isSameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  bool _showAxisLabel(DateTime date) => switch (_range) {
    _ChartRange.day => date.hour % 6 == 0,
    _ChartRange.week => true,
    _ChartRange.month => date.day == 1 || date.day % 5 == 0,
  };

  String _axisLabel(DateTime date) => switch (_range) {
    _ChartRange.day => switch (date.hour) {
      0 => '12a',
      12 => '12p',
      _ => '${date.hour % 12}${date.hour < 12 ? 'a' : 'p'}',
    },
    _ChartRange.week => const [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ][date.weekday - 1],
    _ChartRange.month => '${date.day}',
  };

  String _tooltipLabel(DateTime date) => switch (_range) {
    _ChartRange.day => '${_axisLabel(date)} today',
    _ChartRange.week => '${_axisLabel(date)}, ${formatDate(date)}',
    _ChartRange.month => formatDate(date),
  };
}

class _SpendingBucket {
  _SpendingBucket({required this.date, required this.amount});

  final DateTime date;
  double amount;
}
