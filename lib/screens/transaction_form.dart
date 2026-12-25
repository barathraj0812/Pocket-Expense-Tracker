import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../models/expense.dart';

const incomeSubjects = <String>[
  'Pocket Money',
  'Salary',
  'Scholarship',
  'Gift',
  'Freelance Work',
  'Business Income',
  'Interest',
  'Investment Returns',
  'Refund',
  'Other',
];
const incomeCategories = <String>[
  'Allowance',
  'Salary',
  'Scholarship',
  'Gift',
  'Freelance',
  'Business',
  'Investment Returns',
  'Interest',
  'Refund',
  'Other',
];
const transactionMethods = <String>[
  'Cash',
  'UPI',
  'Bank Transfer',
  'Card',
  'Cheque',
  'Other',
];

class TransactionForm extends StatefulWidget {
  const TransactionForm({
    super.key,
    required this.database,
    required this.type,
    required this.date,
    this.transaction,
  });

  final AppDatabase database;
  final TransactionType type;
  final DateTime date;
  final Expense? transaction;

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _form = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _source = TextEditingController();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  final _customCategory = TextEditingController();
  final _from = TextEditingController();
  final _to = TextEditingController();
  String? _category;
  String? _payment;
  late DateTime _date;
  bool _saving = false;

  bool get _isIncome => widget.type == TransactionType.income;
  bool get _isTransfer => widget.type == TransactionType.transfer;

  @override
  void initState() {
    super.initState();
    final value = widget.transaction;
    _date = value == null ? widget.date : DateTime.parse(value.expenseDate);
    if (value != null) {
      _subject.text = value.subject;
      _source.text = value.source ?? '';
      _amount.text = (value.amountPaise / 100).toStringAsFixed(2);
      _description.text = value.description ?? '';
      if (value.category != null &&
          !incomeCategories.contains(value.category)) {
        _customCategory.text = value.category!;
      }
      _from.text = value.transferFrom ?? '';
      _to.text = value.transferTo ?? '';
      _category = value.category;
      _payment = value.paymentMethod;
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _subject,
      _source,
      _amount,
      _description,
      _customCategory,
      _from,
      _to,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _isTransfer
        ? 'Transfer'
        : _isIncome
        ? 'Income'
        : 'Expense';
    final accent = _isIncome
        ? const Color(0xFF087E8B)
        : Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 18,
        ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.transaction == null ? 'New $title' : 'Edit $title',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
              const SizedBox(height: 14),
              if (_isTransfer) ...[
                _field(_from, 'From account', required: true),
                _field(_to, 'To account', required: true),
              ] else ...[
                _reusableField(
                  _subject,
                  'Subject',
                  _isIncome ? 'income_subject' : 'expense_subject',
                  required: true,
                ),
                if (_isIncome)
                  _reusableField(
                    _source,
                    'Source',
                    'income_source',
                    required: true,
                  ),
              ],
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Amount (₹)'),
                validator: (value) {
                  try {
                    parseAmountPaise(value ?? '');
                    return null;
                  } on FormatException catch (error) {
                    return error.message;
                  }
                },
              ),
              if (!_isTransfer)
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: _isIncome ? 'Income category' : 'Category',
                  ),
                  items: (_isIncome ? incomeCategories : const <String>[])
                      .followedBy(_category == null ? const [] : [_category!])
                      .toSet()
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _category = value),
                ),
              if (!_isTransfer)
                TextFormField(
                  controller: _customCategory,
                  decoration: const InputDecoration(
                    labelText: 'Custom category (optional)',
                  ),
                  onChanged: (value) {
                    _category = value.trim().isEmpty ? _category : value.trim();
                  },
                ),
              DropdownButtonFormField<String>(
                initialValue: _payment,
                decoration: const InputDecoration(
                  labelText: 'Mode of payment (optional)',
                ),
                items: transactionMethods
                    .followedBy(_payment == null ? const [] : [_payment!])
                    .toSet()
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _payment = value),
              ),
              TextFormField(
                controller: _description,
                maxLength: 500,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Transaction date'),
                subtitle: Text(DateFormat('EEE, d MMM yyyy').format(_date)),
                trailing: Icon(Icons.calendar_month, color: accent),
                onTap: () async {
                  final value = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (value != null) setState(() => _date = value);
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(backgroundColor: accent),
                      child: Text(_saving ? 'Saving…' : 'Save $title'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required bool required,
  }) => TextFormField(
    controller: controller,
    maxLength: 100,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(labelText: label),
    validator: required
        ? (value) => value == null || value.trim().isEmpty
              ? '$label is required.'
              : null
        : null,
  );

  Widget _reusableField(
    TextEditingController controller,
    String label,
    String kind, {
    required bool required,
  }) => FutureBuilder<List<String>>(
    future: widget.database.reusableValues(kind),
    builder: (context, snapshot) {
      final values = <String>{
        if (_isIncome && kind == 'income_subject') ...incomeSubjects,
        ...(snapshot.data ?? const <String>[]),
      };
      return TextFormField(
        controller: controller,
        maxLength: 100,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: PopupMenuButton<String>(
            icon: const Icon(Icons.arrow_drop_down),
            onSelected: (value) => controller.text = value,
            itemBuilder: (_) => values
                .map<PopupMenuEntry<String>>(
                  (value) =>
                      PopupMenuItem<String>(value: value, child: Text(value)),
                )
                .toList(),
          ),
        ),
        validator: required
            ? (value) => value == null || value.trim().isEmpty
                  ? '$label is required.'
                  : null
            : null,
      );
    },
  );

  Future<void> _save() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final current = widget.transaction;
      final now = DateTime.now().toUtc().toIso8601String();
      final result = Expense(
        id: current?.id ?? const Uuid().v4(),
        subject: _isTransfer
            ? 'Transfer: ${_from.text.trim()} → ${_to.text.trim()}'
            : _subject.text.trim(),
        amountPaise: parseAmountPaise(_amount.text),
        expenseDate: dateKey(_date),
        createdAt: current?.createdAt ?? now,
        updatedAt: now,
        transactionType: widget.type,
        source: _isIncome ? _source.text.trim() : null,
        transferFrom: _isTransfer ? _from.text.trim() : null,
        transferTo: _isTransfer ? _to.text.trim() : null,
        description: _description.text.trim().isEmpty
            ? null
            : _description.text.trim(),
        paymentMethod: _payment,
        category: _isTransfer ? null : _category,
      );
      if (current == null) {
        await widget.database.addTransaction(result);
      } else {
        await widget.database.updateTransaction(result);
      }
      if (_isIncome) {
        await _saveReusable('income_subject', _subject.text);
        await _saveReusable('income_source', _source.text);
        if ((_category ?? '').trim().isNotEmpty)
          await _saveReusable('income_category', _category!);
      }
      if (mounted) Navigator.pop(context, true);
    } on FormatException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save locally. Your transaction was not changed.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveReusable(String kind, String value) async {
    final saved = await widget.database.reusableValues(kind);
    if (!saved.any(
      (item) => item.toLowerCase() == value.trim().toLowerCase(),
    )) {
      await widget.database.addReusableValue(kind, value);
    }
  }
}
