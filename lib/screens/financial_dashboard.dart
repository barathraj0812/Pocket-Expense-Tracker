import 'package:flutter/material.dart';

import '../data/app_database.dart';
import '../models/expense.dart';
import '../services/financial_summary_service.dart';

enum FinancialPeriod { today, week, month, lastMonth, year, all, custom }

class FinancialDashboard extends StatefulWidget {
  const FinancialDashboard({
    super.key,
    required this.database,
    required this.refreshToken,
  });
  final AppDatabase database;
  final int refreshToken;
  @override
  State<FinancialDashboard> createState() => _FinancialDashboardState();
}

class _FinancialDashboardState extends State<FinancialDashboard> {
  FinancialPeriod _period = FinancialPeriod.month;
  DateTimeRange? _custom;

  (DateTime?, DateTime?) _bounds() {
    final today = DateUtils.dateOnly(DateTime.now());
    return switch (_period) {
      FinancialPeriod.today => (today, today),
      FinancialPeriod.week => (
        today.subtract(Duration(days: today.weekday - 1)),
        today,
      ),
      FinancialPeriod.month => (DateTime(today.year, today.month), today),
      FinancialPeriod.lastMonth => (
        DateTime(today.year, today.month - 1),
        DateTime(today.year, today.month, 0),
      ),
      FinancialPeriod.year => (DateTime(today.year), today),
      FinancialPeriod.all => (null, null),
      FinancialPeriod.custom => (_custom?.start, _custom?.end),
    };
  }

  @override
  Widget build(BuildContext context) {
    final bounds = _bounds();
    return FutureBuilder<FinancialSummary>(
      key: ValueKey(
        '${widget.refreshToken}-${_period.name}-${bounds.$1}-${bounds.$2}',
      ),
      future: FinancialSummaryService(widget.database)
          .load(start: bounds.$1, end: bounds.$2),
      builder: (context, snapshot) {
        final summary = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting &&
            summary == null)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError || summary == null)
          return const Center(
            child: Text('Could not load your financial overview.'),
          );
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'Financial overview',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<FinancialPeriod>(
              initialValue: _period,
              decoration: const InputDecoration(labelText: 'Reporting period'),
              items: const [
                DropdownMenuItem(
                  value: FinancialPeriod.today,
                  child: Text('Today'),
                ),
                DropdownMenuItem(
                  value: FinancialPeriod.week,
                  child: Text('This week'),
                ),
                DropdownMenuItem(
                  value: FinancialPeriod.month,
                  child: Text('This month'),
                ),
                DropdownMenuItem(
                  value: FinancialPeriod.lastMonth,
                  child: Text('Last month'),
                ),
                DropdownMenuItem(
                  value: FinancialPeriod.year,
                  child: Text('This year'),
                ),
                DropdownMenuItem(
                  value: FinancialPeriod.all,
                  child: Text('All time'),
                ),
                DropdownMenuItem(
                  value: FinancialPeriod.custom,
                  child: Text('Custom range'),
                ),
              ],
              onChanged: (value) async {
                if (value == FinancialPeriod.custom) {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    initialDateRange: _custom,
                  );
                  if (range == null) return;
                  setState(() {
                    _custom = range;
                    _period = value!;
                  });
                } else if (value != null) {
                  setState(() => _period = value);
                }
              },
            ),
            const SizedBox(height: 14),
            _balanceCard(context, summary),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _metric(
                    context,
                    'Total income',
                    summary.incomePaise,
                    const Color(0xFF087E8B),
                    Icons.add_circle_outline,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metric(
                    context,
                    'Total expenses',
                    summary.expensePaise,
                    Theme.of(context).colorScheme.error,
                    Icons.remove_circle_outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Financial insights',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${summary.transactionCount} transactions · ${summary.transferCount} transfer${summary.transferCount == 1 ? '' : 's'} excluded from totals',
                    ),
                    if (summary.highestIncome != null)
                      Text(
                        'Highest income: ${summary.highestIncome!.subject} (${formatPaise(summary.highestIncome!.amountPaise)})',
                      ),
                    if (summary.highestExpense != null)
                      Text(
                        'Highest expense: ${summary.highestExpense!.subject} (${formatPaise(summary.highestExpense!.amountPaise)})',
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _balanceCard(BuildContext context, FinancialSummary summary) => Card(
    color: Theme.of(context).colorScheme.primary,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CURRENT BALANCE',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatPaise(summary.balancePaise.abs()),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            summary.balancePaise < 0
                ? 'Deficit for selected period'
                : 'Net savings for selected period',
            style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
          ),
        ],
      ),
    ),
  );

  Widget _metric(
    BuildContext context,
    String label,
    int amount,
    Color color,
    IconData icon,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(
            formatPaise(amount),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
        ],
      ),
    ),
  );
}
