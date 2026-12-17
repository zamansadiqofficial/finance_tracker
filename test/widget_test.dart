import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finance_tracker/controllers/transaction_controller.dart';
import 'package:finance_tracker/data/models/transaction_model.dart';
import 'package:finance_tracker/main.dart';

Future<void> pumpDashboard(WidgetTester tester) async {
  await tester.pumpWidget(const FinanceTrackerApp());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Get started'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    Get.put(TransactionController(preferences));
  });

  testWidgets('dashboard displays the empty state and finance summary', (
    tester,
  ) async {
    await tester.pumpWidget(const FinanceTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Make every dollar\nmake sense.'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('PENNYWISE'), findsOneWidget);
    expect(find.text('Available balance'), findsOneWidget);
    expect(find.text('Your activity starts here'), findsOneWidget);
  });

  testWidgets('splash screen automatically opens the dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const FinanceTrackerApp());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Available balance'), findsOneWidget);
  });

  testWidgets('dashboard empty state opens the transaction form', (
    tester,
  ) async {
    await pumpDashboard(tester);
    final addButton = find.text('Add your first transaction');
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.text('New transaction'), findsOneWidget);
  });

  testWidgets('a valid transaction can be added from the dashboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpDashboard(tester);
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Coffee');
    await tester.enterText(find.byType(TextFormField).at(1), '4.50');
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(Get.find<TransactionController>().totalExpenses, 4.5);
    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
  });

  test(
    'transaction changes update totals and persist between controllers',
    () async {
      final controller = Get.find<TransactionController>();
      final income = FinanceTransaction(
        id: 'income-1',
        title: 'Payday',
        amount: 2500,
        category: 'Salary',
        date: DateTime(2026, 12, 1),
        type: TransactionType.income,
      );
      final expense = FinanceTransaction(
        id: 'expense-1',
        title: 'Groceries',
        amount: 75.5,
        category: 'Food & drink',
        date: DateTime(2026, 12, 2),
        type: TransactionType.expense,
      );

      await controller.addTransaction(income);
      await controller.addTransaction(expense);

      expect(controller.totalIncome, 2500);
      expect(controller.totalExpenses, 75.5);
      expect(controller.balance, 2424.5);

      final preferences = await SharedPreferences.getInstance();
      final restored = TransactionController(preferences);
      await restored.loadTransactions();
      expect(restored.transactions, hasLength(2));
      expect(
        restored.transactions.firstWhere((item) => item.id == 'income-1').title,
        'Payday',
      );
    },
  );

  test(
    'search, type filter, edit, and delete operate on transactions',
    () async {
      final controller = Get.find<TransactionController>();
      final grocery = FinanceTransaction(
        id: 'grocery',
        title: 'Market run',
        amount: 40,
        category: 'Food & drink',
        date: DateTime(2026, 12, 2),
        type: TransactionType.expense,
      );
      final salary = FinanceTransaction(
        id: 'salary',
        title: 'Payday',
        amount: 1500,
        category: 'Salary',
        date: DateTime(2026, 12, 1),
        type: TransactionType.income,
      );
      await controller.addTransaction(grocery);
      await controller.addTransaction(salary);

      controller.searchQuery.value = 'market';
      expect(controller.filteredTransactions.map((item) => item.id), [
        'grocery',
      ]);
      controller.searchQuery.value = '';
      controller.selectedFilter.value = 'Income';
      expect(controller.filteredTransactions.map((item) => item.id), [
        'salary',
      ]);

      await controller.updateTransaction(
        FinanceTransaction(
          id: 'salary',
          title: 'Monthly salary',
          amount: 1600,
          category: 'Salary',
          date: salary.date,
          type: salary.type,
        ),
      );
      expect(controller.totalIncome, 1600);

      await controller.deleteTransaction('salary');
      expect(controller.transactions.map((item) => item.id), ['grocery']);
    },
  );
}
