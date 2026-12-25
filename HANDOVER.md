# Income / Transfer Upgrade Handover

## Completed features

- Database schema version 5 adds `transaction_type`, `source`,
  `transfer_from`, and `transfer_to` to the existing `expenses` table.
  The migration defaults every existing record to `expense`, retaining its ID,
  amount, date, description, category, payment method, timestamps, tombstone,
  and sync state.
- The existing `Expense` model now represents expense, income, and transfer
  records through `TransactionType`.
- Income entry/editing is available with required subject, source, and amount;
  optional category, payment mode, and description; reusable income subjects,
  sources, and categories; and duplicate-submit prevention while saving.
- Transfer entry/editing is available with from-account, to-account, amount,
  payment mode, description, and date. Transfers are stored as their own type.
- An Expense/Income selector was added above the existing bottom navigation.
- Transaction History now searches combined transactions and filters All,
  Income, Expense, and Transfer. Transaction rows use text, icons, and signs
  to distinguish types.
- A financial overview calculates income, expenses, and balance by period.
  Transfers are counted separately and excluded from balance calculations.
- Excel export now includes Financial Overview, Income, and Expenses tabs.
  The Financial Overview is populated with cumulative values from exported
  records; it does not yet provide the requested formatted monthly formula
  ledger or monthly summary worksheets.
- Backup validation accepts schema v5, including the transaction columns and
  reusable income values table.
- Added a database regression test for income 5,000, expenses 1,200 and 800,
  plus a transfer 2,000. It asserts a balance of 3,000 and confirms that the
  transfer is excluded.

## Modified and untracked files

Modified implementation/test files:

- `lib/data/app_database.dart`
- `lib/models/expense.dart`
- `lib/screens/expense_search_screen.dart`
- `lib/screens/home_screen.dart`
- `lib/services/excel_export_service.dart`
- `test/database_test.dart`

New implementation/test files:

- `lib/screens/financial_dashboard.dart`
- `lib/screens/transaction_form.dart`
- `lib/services/financial_summary_service.dart`
- `test/transaction_database_test.dart`

Pre-existing/unrelated untracked artifacts left untouched:

- `Screenshot1.jpg`
- `Screenshot2.jpg`
- `android/.kotlin/`
- `pocket_expense_trackerv1.apk`
- `pocket_expense_trackerv2.apk`

## Pending work

- **Google Sheets redesign:** Current Sheets sync remains expense-oriented. It
  does not create Financial Overview, Income, and Expense worksheets and does
  not write source/type/transfer fields or the required monthly formula-ledger.
  Do not start this until the local core flow is fully verified.
- **Recurring reminders:** No notification/reminder implementation or
  dependency has been added.
- **Three-mode analytics:** Existing expense analytics remains intact, but the
  requested Income / Expense / Combined analytics modes and comparisons are
  not implemented.
- **Calendar integration:** The selector can display income in the current
  calendar's yearly values, but date indicators for income-only, expense-only,
  and mixed dates are not implemented.
- **Excel completion:** Required monthly summary worksheets, monthly headings,
  formatting, and formula-based opening/closing balance sections remain pending.

## Verification status

- `git diff --check`: completed with no whitespace errors.
- `dart analyze`: completed once after the implementation and reported **No
  issues found**. A later verification attempt hung after printing
  `Analyzing pocket_expense_tracker...`, so it did not produce a second result.
- `flutter test --reporter expanded`: attempted twice. Both attempts emitted
  no test-discovery output and were stopped after more than a minute. No test
  passed or failed result was produced by the Flutter runner in this session.
- `flutter build apk --release`: started once and emitted no output before it
  was stopped. No release APK result was produced.
- The Flutter SDK is at `C:\src\flutter` (Flutter 3.47.8 / Dart 3.13.7).
  It has a silent startup/hang issue in this environment. A stale zero-byte
  SDK cache lock file was removed and no Dart/Flutter/Gradle process remained,
  but Flutter commands continued to hang before startup output. This is an SDK
  or host-environment issue, not a confirmed project test failure.

## Known issues and review points

- Full regression, widget, migration, Excel, backup, and release verification
  is incomplete because Flutter commands do not start successfully here.
- Google Sheets currently serializes the expanded model using the old expense
  sheet contract, so income/transfer sync must be considered unsupported until
  the dedicated Sheets redesign is implemented and tested.
- Backup validation was upgraded for schema v5. Existing local SQLite backups
  from schema v4 should be inspected through the restore migration flow before
  relying on them; no end-to-end restore test was run after the v5 change.
- No Android app ID, OAuth setup, or release signing configuration was modified.

## Exact next steps

1. Repair the Flutter SDK/host startup issue, then run `flutter test --reporter expanded`.
2. Fix only failures attributable to the current upgrade; rerun the full suite.
3. Run `dart analyze` and `flutter build apk --release` after the SDK works.
4. Manually test add, edit, delete, and filter flows for expense, income, and
   transfer; verify transfers do not alter the dashboard balance.
5. Test schema-v4-to-v5 upgrade and backup restore with a copied database.
6. Implement and test the Google Sheets redesign as a separate phase.
7. Implement recurring-income reminders and three-mode analytics in subsequent
   focused phases.
