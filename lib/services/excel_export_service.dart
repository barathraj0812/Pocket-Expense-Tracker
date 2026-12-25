import 'dart:typed_data';

import 'package:excel/excel.dart'
    show
        CellIndex,
        CellStyle,
        DateCellValue,
        DoubleCellValue,
        Excel,
        NumFormat,
        TextCellValue;

import '../models/expense.dart';

Uint8List createExpenseWorkbook(List<Expense> expenses) {
  final workbook = Excel.createExcel();
  final overview = workbook['Financial Overview'];
  overview.appendRow(
    const [
      'Date',
      'Transaction',
      'Type',
      'Income (₹)',
      'Expense (₹)',
      'Cumulative Income (₹)',
      'Cumulative Expense (₹)',
      'Current Balance (₹)',
    ].map(TextCellValue.new).toList(),
  );
  var cumulativeIncome = 0;
  var cumulativeExpense = 0;
  for (final transaction in [
    ...expenses,
  ]..sort((a, b) => a.expenseDate.compareTo(b.expenseDate))) {
    if (transaction.transactionType == TransactionType.income)
      cumulativeIncome += transaction.amountPaise;
    if (transaction.transactionType == TransactionType.expense)
      cumulativeExpense += transaction.amountPaise;
    final date = _dateCell(transaction.expenseDate);
    overview.appendRow([
      date,
      TextCellValue(transaction.subject),
      TextCellValue(transaction.transactionType.label),
      transaction.transactionType == TransactionType.income
          ? DoubleCellValue(transaction.amountPaise / 100)
          : TextCellValue(''),
      transaction.transactionType == TransactionType.expense
          ? DoubleCellValue(transaction.amountPaise / 100)
          : TextCellValue(''),
      DoubleCellValue(cumulativeIncome / 100),
      DoubleCellValue(cumulativeExpense / 100),
      DoubleCellValue((cumulativeIncome - cumulativeExpense) / 100),
    ]);
  }
  final incomeSheet = workbook['Income'];
  incomeSheet.appendRow(
    const [
      'Date',
      'Subject',
      'Source',
      'Category',
      'Description',
      'Payment Mode',
      'Amount (₹)',
    ].map(TextCellValue.new).toList(),
  );
  for (final item in expenses.where(
    (item) => item.transactionType == TransactionType.income,
  )) {
    incomeSheet.appendRow([
      _dateCell(item.expenseDate),
      TextCellValue(item.subject),
      TextCellValue(item.source ?? ''),
      TextCellValue(item.category ?? ''),
      TextCellValue(item.description ?? ''),
      TextCellValue(item.paymentMethod ?? ''),
      DoubleCellValue(item.amountPaise / 100),
    ]);
  }
  final sheet = workbook['Expenses'];
  sheet.appendRow(
    const [
      'Date',
      'Subject',
      'Amount (₹)',
      'Category',
      'Description',
      'Payment Method',
    ].map(TextCellValue.new).toList(),
  );
  for (final expense in expenses.where(
    (item) => item.transactionType == TransactionType.expense,
  )) {
    final date = _dateCell(expense.expenseDate);
    sheet.appendRow([
      date,
      TextCellValue(expense.subject),
      DoubleCellValue(expense.amountPaise / 100),
      TextCellValue(expense.category ?? ''),
      TextCellValue(expense.description ?? ''),
      TextCellValue(expense.paymentMethod ?? ''),
    ]);
    final rowIndex = sheet.rows.length - 1;
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex))
        .cellStyle = CellStyle(
      numberFormat: NumFormat.custom(formatCode: '0.00'),
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        .cellStyle = CellStyle(
      numberFormat: NumFormat.custom(formatCode: 'dd-mm-yyyy'),
    );
  }
  final bytes = workbook.encode();
  if (bytes == null) throw StateError('Could not encode the expense workbook.');
  return Uint8List.fromList(bytes);
}

DateCellValue _dateCell(String value) {
  final parts = value.split('-');
  if (parts.length != 3)
    throw FormatException('Invalid transaction date: $value');
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null)
    throw FormatException('Invalid transaction date: $value');
  return DateCellValue(year: year, month: month, day: day);
}
