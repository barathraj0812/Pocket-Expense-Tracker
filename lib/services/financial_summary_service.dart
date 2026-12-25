import '../data/app_database.dart';
import '../models/expense.dart';

class FinancialSummary {
  const FinancialSummary({
    required this.incomePaise,
    required this.expensePaise,
    required this.transferCount,
    required this.transactionCount,
    required this.transactions,
  });

  final int incomePaise;
  final int expensePaise;
  final int transferCount;
  final int transactionCount;
  final List<Expense> transactions;
  int get balancePaise => incomePaise - expensePaise;

  Expense? get highestIncome => _highest(TransactionType.income);
  Expense? get highestExpense => _highest(TransactionType.expense);
  Expense? _highest(TransactionType type) {
    final matches = transactions
        .where((item) => item.transactionType == type)
        .toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) => b.amountPaise.compareTo(a.amountPaise));
    return matches.first;
  }
}

class FinancialSummaryService {
  const FinancialSummaryService(this.database);
  final AppDatabase database;

  Future<FinancialSummary> load({DateTime? start, DateTime? end}) async {
    final rows = await database.transactions(startDate: start, endDate: end);
    var income = 0;
    var expense = 0;
    var transfers = 0;
    for (final item in rows) {
      switch (item.transactionType) {
        case TransactionType.income:
          income += item.amountPaise;
        case TransactionType.expense:
          expense += item.amountPaise;
        case TransactionType.transfer:
          transfers++;
      }
    }
    return FinancialSummary(
      incomePaise: income,
      expensePaise: expense,
      transferCount: transfers,
      transactionCount: rows.length,
      transactions: rows,
    );
  }
}
