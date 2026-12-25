import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_expense_tracker/data/app_database.dart';
import 'package:pocket_expense_tracker/models/expense.dart';
import 'package:pocket_expense_tracker/services/financial_summary_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'income and expense produce a correct balance while transfers are excluded',
    () async {
      final directory = await Directory.systemTemp.createTemp('transactions_');
      final database = AppDatabase(
        pathOverride: '${directory.path}/transactions.db',
      );
      await database.open();
      const now = '2026-11-01T00:00:00Z';
      Future<void> add(String id, TransactionType type, int amount) =>
          database.add(
            Expense(
              id: id,
              subject: id,
              amountPaise: amount,
              expenseDate: '2026-11-01',
              createdAt: now,
              updatedAt: now,
              transactionType: type,
            ),
          );
      await add('income', TransactionType.income, 500000);
      await add('expense-one', TransactionType.expense, 120000);
      await add('expense-two', TransactionType.expense, 80000);
      await add('transfer', TransactionType.transfer, 200000);
      final summary = await FinancialSummaryService(database).load();
      expect(summary.incomePaise, 500000);
      expect(summary.expensePaise, 200000);
      expect(summary.balancePaise, 300000);
      expect(summary.transferCount, 1);
      expect(
        await database.transactions(type: TransactionType.income),
        hasLength(1),
      );
      await database.close();
      await directory.delete(recursive: true);
    },
  );

  test('income keeps paise precision, supports search, and stays out of expense analytics', () async {
    final directory = await Directory.systemTemp.createTemp('income_');
    final database = AppDatabase(pathOverride: '${directory.path}/income.db');
    await database.open();
    const timestamp = '2026-11-03T00:00:00Z';
    await database.add(
      const Expense(
        id: 'salary',
        subject: 'Salary',
        amountPaise: 123456,
        expenseDate: '2026-11-03',
        createdAt: timestamp,
        updatedAt: timestamp,
        transactionType: TransactionType.income,
        source: 'Employer',
      ),
    );
    await database.add(
      const Expense(
        id: 'coffee',
        subject: 'Coffee',
        amountPaise: 1250,
        expenseDate: '2026-11-03',
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );

    expect(
      (await database.searchTransactions(query: 'Employer')).single.id,
      'salary',
    );
    expect((await database.analyticsTotals())['total_paise'], 1250);
    expect(await database.financialTotals(), {
      'incomePaise': 123456,
      'expensePaise': 1250,
    });

    final income = (await database.transactions(type: TransactionType.income))
        .single;
    final edited = income.copyWith(updatedAt: '2026-11-04T00:00:00Z');
    await database.updateTransaction(edited);
    await database.delete(edited);
    expect(await database.transactions(type: TransactionType.income), isEmpty);
    await database.close();
    await directory.delete(recursive: true);
  });
}
