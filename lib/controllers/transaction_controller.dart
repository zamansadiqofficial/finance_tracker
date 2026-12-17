import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/transaction_model.dart';

class TransactionController extends GetxController {
  TransactionController(this._preferences);

  static const _storageKey = 'finance_tracker.transactions';
  final SharedPreferences _preferences;
  final transactions = <FinanceTransaction>[].obs;
  final searchQuery = ''.obs;
  final selectedFilter = 'All'.obs;

  double get totalIncome => transactions
      .where((transaction) => transaction.isIncome)
      .fold(0, (total, transaction) => total + transaction.amount);

  double get totalExpenses => transactions
      .where((transaction) => !transaction.isIncome)
      .fold(0, (total, transaction) => total + transaction.amount);

  double get balance => totalIncome - totalExpenses;

  List<FinanceTransaction> get filteredTransactions {
    final query = searchQuery.value.trim().toLowerCase();
    return transactions.where((transaction) {
      final matchesType = switch (selectedFilter.value) {
        'Income' => transaction.isIncome,
        'Expenses' => !transaction.isIncome,
        _ => true,
      };
      final matchesQuery =
          query.isEmpty ||
          transaction.title.toLowerCase().contains(query) ||
          transaction.category.toLowerCase().contains(query);
      return matchesType && matchesQuery;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  List<FinanceTransaction> get recentTransactions =>
      (transactions.toList()..sort((a, b) => b.date.compareTo(a.date)))
          .take(4)
          .toList();

  Future<void> loadTransactions() async {
    final stored = _preferences.getString(_storageKey);
    if (stored == null) return;
    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      transactions.assignAll(
        decoded.map(
          (item) => FinanceTransaction.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        ),
      );
    } on FormatException catch (error, stackTrace) {
      debugPrint('Could not decode saved transactions: $error\n$stackTrace');
      rethrow;
    } on TypeError catch (error, stackTrace) {
      debugPrint(
        'Saved transaction data has an invalid shape: $error\n$stackTrace',
      );
      rethrow;
    }
  }

  Future<void> addTransaction(FinanceTransaction transaction) async {
    transactions.add(transaction);
    await _save();
  }

  Future<void> updateTransaction(FinanceTransaction updated) async {
    final index = transactions.indexWhere((item) => item.id == updated.id);
    if (index == -1) return;
    transactions[index] = updated;
    await _save();
  }

  Future<void> deleteTransaction(String id) async {
    transactions.removeWhere((item) => item.id == id);
    await _save();
  }

  Future<void> _save() async {
    final encoded = jsonEncode(
      transactions.map((item) => item.toJson()).toList(),
    );
    final saved = await _preferences.setString(_storageKey, encoded);
    if (!saved) {
      throw StateError('Transactions could not be saved to local storage.');
    }
  }
}
