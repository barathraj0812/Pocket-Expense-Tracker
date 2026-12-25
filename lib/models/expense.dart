enum TransactionType { expense, income, transfer }

extension TransactionTypeX on TransactionType {
  String get databaseValue => name;
  String get label => switch (this) {
    TransactionType.expense => 'Expense',
    TransactionType.income => 'Income',
    TransactionType.transfer => 'Transfer',
  };
}

class Expense {
  const Expense({
    required this.id,
    required this.subject,
    required this.amountPaise,
    required this.expenseDate,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.paymentMethod,
    this.category,
    this.deletedAt,
    this.transactionType = TransactionType.expense,
    this.source,
    this.transferFrom,
    this.transferTo,
  });
  final String id, subject, expenseDate, createdAt, updatedAt;
  final int amountPaise;
  final String? description, paymentMethod, category, deletedAt;
  final TransactionType transactionType;
  final String? source, transferFrom, transferTo;

  Expense copyWith({
    String? subject,
    int? amountPaise,
    String? expenseDate,
    String? createdAt,
    String? updatedAt,
    String? description,
    String? paymentMethod,
    String? category,
    String? deletedAt,
    TransactionType? transactionType,
    String? source,
    String? transferFrom,
    String? transferTo,
  }) => Expense(
    id: id,
    subject: subject ?? this.subject,
    amountPaise: amountPaise ?? this.amountPaise,
    expenseDate: expenseDate ?? this.expenseDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    description: description ?? this.description,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    category: category ?? this.category,
    deletedAt: deletedAt ?? this.deletedAt,
    transactionType: transactionType ?? this.transactionType,
    source: source ?? this.source,
    transferFrom: transferFrom ?? this.transferFrom,
    transferTo: transferTo ?? this.transferTo,
  );
  factory Expense.fromMap(Map<String, Object?> m) => Expense(
    id: m['id'] as String,
    subject: m['subject'] as String,
    amountPaise: m['amount_paise'] as int,
    expenseDate: m['expense_date'] as String,
    createdAt: m['created_at'] as String,
    updatedAt: m['updated_at'] as String,
    description: m['description'] as String?,
    paymentMethod: m['payment_method'] as String?,
    category: m['category'] as String?,
    deletedAt: m['deleted_at'] as String?,
    transactionType: TransactionType.values.firstWhere(
      (type) => type.databaseValue == (m['transaction_type'] ?? 'expense'),
      orElse: () => TransactionType.expense,
    ),
    source: m['source'] as String?,
    transferFrom: m['transfer_from'] as String?,
    transferTo: m['transfer_to'] as String?,
  );
  Map<String, Object?> toMap() => {
    'id': id,
    'subject': subject,
    'amount_paise': amountPaise,
    'expense_date': expenseDate,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'description': description,
    'payment_method': paymentMethod,
    'category': category,
    'deleted_at': deletedAt,
    'transaction_type': transactionType.databaseValue,
    'source': source,
    'transfer_from': transferFrom,
    'transfer_to': transferTo,
  };
}

int parseAmountPaise(String input) {
  final value = input.trim();
  if (!RegExp(r'^(?:0|[1-9]\d*)(?:\.\d{1,2})?$').hasMatch(value)) {
    throw const FormatException(
      'Enter a valid amount with up to two decimal places.',
    );
  }
  final parts = value.split('.');
  final rupees = BigInt.parse(parts[0]);
  final paise = BigInt.from(
    parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0')),
  );
  final amount = rupees * BigInt.from(100) + paise;
  if (amount <= BigInt.zero) {
    throw const FormatException('Amount must be greater than zero.');
  }
  if (amount > BigInt.from(0x7fffffffffffffff)) {
    throw const FormatException(
      'Amount exceeds the maximum value supported by local storage.',
    );
  }
  return amount.toInt();
}

String formatPaise(int paise) =>
    '₹${(paise ~/ 100)}.${(paise % 100).toString().padLeft(2, '0')}';
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
