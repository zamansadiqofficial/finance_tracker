import 'package:get/get.dart';

import '../../views/dashboard_view.dart';
import '../../views/insights_view.dart';
import '../../views/splash_view.dart';
import '../../views/transaction_form_view.dart';
import '../../views/transactions_view.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const dashboard = '/';
  static const transactions = '/transactions';
  static const insights = '/insights';
  static const transactionForm = '/transaction';
}

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: SplashView.new),
    GetPage(name: AppRoutes.dashboard, page: DashboardView.new),
    GetPage(name: AppRoutes.transactions, page: TransactionsView.new),
    GetPage(name: AppRoutes.insights, page: InsightsView.new),
    GetPage(
      name: AppRoutes.transactionForm,
      page: () => TransactionFormView(transaction: Get.arguments),
    ),
  ];
}
