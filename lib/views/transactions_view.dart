import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_pages.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../controllers/transaction_controller.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/empty_state.dart';
import '../widgets/transaction_tile.dart';

class TransactionsView extends GetView<TransactionController> {
  const TransactionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(AppRoutes.transactionForm),
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Obx(() {
          final transactions = controller.filteredTransactions;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your money, in motion',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 4),
                    const Text('Transactions', style: AppTextStyles.heading),
                    const SizedBox(height: 18),
                    TextField(
                      onChanged: (value) =>
                          controller.searchQuery.value = value,
                      decoration: const InputDecoration(
                        hintText: 'Search transactions',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final filter in ['All', 'Expenses', 'Income'])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected:
                                    controller.selectedFilter.value == filter,
                                onSelected: (_) =>
                                    controller.selectedFilter.value = filter,
                                selectedColor: AppColors.mint,
                                labelStyle: TextStyle(
                                  color:
                                      controller.selectedFilter.value == filter
                                      ? AppColors.greenDark
                                      : AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide.none,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: transactions.isEmpty
                    ? Center(
                        child: EmptyState(
                          title: controller.transactions.isEmpty
                              ? 'No transactions yet'
                              : 'Nothing matches your search',
                          message: controller.transactions.isEmpty
                              ? 'Add an income or expense and it will appear here.'
                              : 'Try another search term or change the filter.',
                          icon: controller.transactions.isEmpty
                              ? Icons.receipt_long_outlined
                              : Icons.search_off_rounded,
                          actionLabel: controller.transactions.isEmpty
                              ? 'Add your first transaction'
                              : null,
                          onAction: controller.transactions.isEmpty
                              ? () => Get.toNamed(AppRoutes.transactionForm)
                              : null,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                        itemCount: transactions.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          indent: 58,
                          color: AppColors.border,
                        ),
                        itemBuilder: (context, index) {
                          final transaction = transactions[index];
                          return TransactionTile(
                            transaction: transaction,
                            onTap: () => Get.toNamed(
                              AppRoutes.transactionForm,
                              arguments: transaction,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
