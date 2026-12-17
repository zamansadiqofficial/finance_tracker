import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';
import '../controllers/transaction_controller.dart';
import '../data/models/transaction_model.dart';
import '../utils/formatters.dart';

class TransactionFormView extends StatefulWidget {
  const TransactionFormView({this.transaction, super.key});

  final FinanceTransaction? transaction;

  @override
  State<TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  static const _expenseCategories = [
    'Food & drink',
    'Transport',
    'Shopping',
    'Bills',
    'Health',
    'Entertainment',
    'Other',
  ];
  static const _incomeCategories = ['Salary', 'Freelance', 'Gift', 'Other'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final Rx<TransactionType> _type;
  late final RxString _category;
  late final Rx<DateTime> _date;
  final _isSaving = false.obs;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _titleController = TextEditingController(text: transaction?.title ?? '');
    _amountController = TextEditingController(
      text: transaction?.amount.toStringAsFixed(2) ?? '',
    );
    _type = (transaction?.type ?? TransactionType.expense).obs;
    _category = (transaction?.category ?? 'Food & drink').obs;
    _date = (transaction?.date ?? DateTime.now()).obs;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit transaction' : 'New transaction'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                _isEditing
                    ? 'Update the details below.'
                    : 'Keep your money picture up to date.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 22),
              Obx(
                () => SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Expense'),
                      icon: Icon(Icons.north_east_rounded),
                    ),
                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Income'),
                      icon: Icon(Icons.south_west_rounded),
                    ),
                  ],
                  selected: {_type.value},
                  onSelectionChanged: (selection) {
                    _type.value = selection.first;
                    final categories = _categories;
                    if (!categories.contains(_category.value)) {
                      _category.value = categories.first;
                    }
                  },
                ),
              ),
              const SizedBox(height: 22),
              const Text('Title', style: AppTextStyles.body),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: _type.value == TransactionType.expense
                      ? 'e.g. Weekly groceries'
                      : 'e.g. Salary',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              const Text('Amount', style: AppTextStyles.body),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixText: '\$ ',
                ),
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');
                  if (amount == null || !amount.isFinite || amount <= 0) {
                    return 'Enter an amount greater than zero.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              const Text('Category', style: AppTextStyles.body),
              const SizedBox(height: 8),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: _categories.contains(_category.value)
                      ? _category.value
                      : _categories.first,
                  decoration: const InputDecoration(),
                  items: [
                    for (final category in _categories)
                      DropdownMenuItem(
                        value: category,
                        child: Text('${categoryIcon(category)}  $category'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) _category.value = value;
                  },
                ),
              ),
              const SizedBox(height: 18),
              const Text('Date', style: AppTextStyles.body),
              const SizedBox(height: 8),
              Obx(
                () => OutlinedButton.icon(
                  onPressed: _pickDate,
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(formatDate(_date.value, includeYear: true)),
                ),
              ),
              const SizedBox(height: 28),
              Obx(
                () => FilledButton(
                  onPressed: _isSaving.value ? null : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: AppColors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    _isSaving.value
                        ? 'Saving...'
                        : _isEditing
                        ? 'Save changes'
                        : 'Add transaction',
                  ),
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 10),
                Obx(
                  () => TextButton.icon(
                    onPressed: _isSaving.value ? null : _delete,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.red,
                    ),
                    label: const Text(
                      'Delete transaction',
                      style: TextStyle(color: AppColors.red),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<String> get _categories => _type.value == TransactionType.income
      ? _incomeCategories
      : _expenseCategories;

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.value,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (selected != null) _date.value = selected;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _isSaving.value = true;
    final existing = widget.transaction;
    final transaction = FinanceTransaction(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      category: _category.value,
      date: _date.value,
      type: _type.value,
    );
    try {
      final controller = Get.find<TransactionController>();
      if (existing == null) {
        await controller.addTransaction(transaction);
      } else {
        await controller.updateTransaction(transaction);
      }
      Get.back();
      Get.snackbar(
        'Saved',
        existing == null
            ? 'Your transaction has been added.'
            : 'Your changes have been saved.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    } catch (error) {
      Get.snackbar(
        'Could not save',
        'Please try again. $error',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    } finally {
      _isSaving.value = false;
    }
  }

  Future<void> _delete() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text(
          'This transaction will be removed from your activity and totals.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await Get.find<TransactionController>().deleteTransaction(
        widget.transaction!.id,
      );
      Get.back();
      Get.snackbar(
        'Deleted',
        'The transaction has been removed.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    } catch (error) {
      Get.snackbar(
        'Could not delete',
        'Please try again. $error',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(14),
      );
    }
  }
}
