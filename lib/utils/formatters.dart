import '../data/models/transaction_model.dart';

String formatMoney(num amount, {bool withSign = false}) {
  final isNegative = amount < 0;
  final value = amount.abs().toStringAsFixed(2);
  final parts = value.split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  final sign = isNegative
      ? '-'
      : withSign
      ? '+'
      : '';
  return '$sign\$$whole.${parts.last}';
}

String formatDate(DateTime date, {bool includeYear = false}) {
  const months = [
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
  final day = date.day.toString().padLeft(2, '0');
  return includeYear
      ? '${months[date.month - 1]} $day, ${date.year}'
      : '${months[date.month - 1]} $day';
}

String categoryIcon(String category) => switch (category) {
  'Food & drink' => '🍽',
  'Transport' => '🚕',
  'Shopping' => '🛍',
  'Bills' => '🏠',
  'Health' => '💊',
  'Entertainment' => '🎬',
  'Salary' => '💼',
  'Freelance' => '💻',
  'Gift' => '🎁',
  _ => '✨',
};

int categoryColorIndex(String category) {
  const categories = [
    'Food & drink',
    'Transport',
    'Shopping',
    'Bills',
    'Health',
    'Entertainment',
    'Salary',
    'Freelance',
    'Gift',
  ];
  return categories.indexOf(category).clamp(0, 5);
}

String transactionTypeLabel(TransactionType type) =>
    type == TransactionType.income ? 'Income' : 'Expense';
