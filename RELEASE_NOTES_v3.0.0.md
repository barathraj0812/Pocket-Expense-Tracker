# Pocket Expense Tracker

## Version 3.0.0

Pocket Expense Tracker v3.0.0 expands the app from expense-only tracking into a unified local transaction manager. The release adds income and transfer workflows, updates the financial overview, and extends synchronization, backup, restore, and workbook export to support the expanded transaction model.

## Major New Features

- **Complete income management:** Record income with a required subject, source, and amount, plus optional category, payment method, description, and date.
- **Expense/Income switching:** Switch the primary transaction view between expenses and income from the home screen.
- **Transfer transactions:** Record transfers with source account, destination account, amount, payment method, description, and date. Transfers are tracked separately from income and expenses.
- **Income categories and sources:** Use reusable income subjects, sources, and categories when entering income.
- **Income editing, deletion, and search:** Edit and delete income records, and find income through combined transaction history and search filters.

## Dashboard & Financial Management

- The financial overview now reports **total income**, **total expenses**, and **net balance** for the selected period.
- Transfers are counted separately and excluded from income, expense, and net-balance calculations.
- Financial calculations use the unified transaction type so income and expense totals remain distinct.
- Monetary values continue to use integer paise in the database and calculation paths, preserving exact paise precision.

## Google Sheets Integration

- Income synchronizes to a dedicated **Income** worksheet; expenses remain in the **Expenses** worksheet.
- Transaction IDs are stored as stable synchronization metadata so retries and edits target the same logical record.
- Synchronization is duplicate-safe: repeated writes and interrupted retries do not create additional logical rows for the same transaction ID.
- Deletions synchronize as tombstones. Visible transaction cells are cleared while the ID and deletion timestamp remain available for reconciliation.
- Offline changes are retained in the local synchronization queue and can be synchronized when connectivity and authorization are available again through foreground or manual sync.
- Existing spreadsheet layouts are validated and migrated conservatively; unrecognized layouts are left unchanged and reported rather than overwritten.

## Backup, Restore & Export

- Local and Google Drive backup validation accepts income and transfer transaction fields introduced by the v3 database schema.
- Existing backups from supported earlier database versions remain eligible for migration, with legacy transaction records defaulting to the expense type.
- Restore keeps transaction identity and synchronization metadata, validates the restored database, and creates recovery/safety copies as part of the restore flow.
- Excel workbook export now includes **Financial Overview**, **Income**, and **Expenses** worksheets, with cumulative income, expense, and balance values in the overview.

## Database & Reliability Improvements

- A unified transaction architecture represents expenses, income, and transfers in the existing transaction model using an explicit transaction type.
- Database schema migration advances to schema version 5 and adds transaction type, income source, and transfer account fields while retaining existing record IDs and data.
- Legacy backup validation and migration include the expanded schema and reusable income values.
- Transaction integrity is reinforced through required amounts, valid transaction types, stable IDs, timestamped updates, tombstones, and durable synchronization state.
- Duplicate submission prevention reduces accidental repeated saves during transaction entry.

## Bug Fixes & Improvements

- Fixed financial totals so transfers do not change the net balance.
- Improved transaction history to distinguish income, expenses, and transfers with appropriate labels, signs, and filters.
- Improved spreadsheet migration and retry handling to avoid duplicate rows and prevent deleted records from being recreated by older queued operations.
- Improved backup restore safeguards, including validation before replacement and sync pausing after restoring a historical snapshot for review.
- Preserved exact paise values across local storage, calculations, synchronization, and export conversion.

## Technical Information

- **Version:** 3.0.0
- **Platform:** Android
- **Technology:** Flutter and SQLite
- **Package ID:** `dev.pages.barath.pocketexpense`

## Upgrade Information

Users upgrading from earlier versions should retain their existing expense history, subject to successful database migration. Existing records are migrated as expenses and retain their existing identifiers and core transaction data.

Create and verify a backup before upgrading. As with any database migration or restore operation, keep the backup available until the upgraded installation has been reviewed.

## What's Next

Future development may include historical data import and improved financial analytics. These are planned enhancements and are not part of v3.0.0.

