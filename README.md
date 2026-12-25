# Pocket Expense Tracker

Pocket Expense Tracker is an offline-first Flutter Android application for recording and reviewing personal expenses, income, and transfers. Local transaction data is stored in SQLite. Optional Google Sheets synchronization, workbook export, analytics, and user-initiated backups help users manage and protect their financial records.

## Latest Version: v3.0.0

- **Version:** 3.0.0
- **Platform:** Android
- **Technology:** Flutter and SQLite
- **Android application ID:** `dev.pages.barath.pocketexpense`

Download the latest APK from the [GitHub Releases page](https://github.com/barathraj0812/Pocket-Expense-Tracker/releases/latest).

> **Installation note:** The app uses the application ID `dev.pages.barath.pocketexpense`. An older installation using `com.example.pocket_expense_tracker` is a separate Android application with separate private storage. Back up or export existing data and verify it before switching installations.

## What's New in v3.0.0

- Added complete income entry, editing, deletion, and search workflows.
- Added expense/income switching on the home screen.
- Added transfer transactions with source and destination accounts.
- Added reusable income subjects, sources, and categories.
- Added financial overview totals for income, expenses, and net balance.
- Added separate Google Sheets synchronization for income and expenses.
- Added stable transaction IDs, duplicate-safe retries, deletion tombstones, and queued offline synchronization.
- Extended backup validation, restore migration, and Excel workbook export for the unified transaction model.

## Features

### Transactions

- Add, edit, and delete expenses with a subject, amount, date, description, category, and payment method.
- Add, edit, and delete income with a subject, source, amount, date, optional category, payment method, and description.
- Record transfers between accounts with an amount, date, payment method, and description.
- Browse expenses and income separately from the home screen.
- Search combined transaction history and filter by All, Income, Expense, or Transfer.
- Amounts are stored and calculated as integer paise for exact monetary precision.
- Save reusable expense subjects and reusable income subjects, sources, and categories.

### Dashboard and financial management

- Review total income, total expenses, and net balance for a selected period.
- Transfers are displayed separately and excluded from income, expense, and balance totals.
- Browse calendar and monthly values for the selected transaction type.
- Review expense analytics by date range, subject, category, payment method, and spending trend.
- Export the available analytics report.

### Google Sheets synchronization

- Connect an authorized Google account and synchronize transactions to a spreadsheet.
- Expenses are synchronized to the **Expenses** worksheet and income to the **Income** worksheet.
- Stable transaction IDs and deletion timestamps are stored in hidden synchronization columns.
- Repeated writes are duplicate-safe, and deletion tombstones prevent removed records from being recreated by older retries.
- Changes made while synchronization cannot complete remain in a local queue for a later foreground or manual sync.
- Synchronization is not a continuous background service and requires Google authentication, API access, and network connectivity when communicating with Google.

### Export, backup, and restore

- Export selected records to an `.xlsx` workbook generated locally.
- Workbook exports include **Financial Overview**, **Income**, and **Expenses** worksheets.
- Create a local SQLite backup using Android's document picker.
- Upload, list, and restore app-created backups in Google Drive.
- Validate backups before restore, retain recovery copies during replacement, and pause Sheets synchronization after restoring a historical snapshot for review.

## Install on Android

1. Open the [GitHub Releases page](https://github.com/barathraj0812/Pocket-Expense-Tracker/releases/latest).
2. Download the APK attached to the release.
3. Open the APK from the browser download notification or the Downloads folder.
4. If Android asks, allow installation from that specific source.
5. Open Pocket Expense Tracker.

Install APKs only from sources you trust. Installing over an existing copy may fail if the APK is incompatible or signed with a different certificate. No Google Play listing is configured for this project.

## Build from Source

### Requirements

- Git
- A Flutter SDK compatible with the Dart constraint in `pubspec.yaml` (`^3.13.5`)
- Android Studio or another working Android SDK/build-tools installation

### Debug build

```powershell
git clone https://github.com/barathraj0812/Pocket-Expense-Tracker.git
cd Pocket-Expense-Tracker
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

### Release APK

Release builds require a release keystore and `android/key.properties`. Keep signing credentials outside source control. Configure your own signing setup before building a release from a fresh clone.

```powershell
flutter build apk --release
```

Flutter writes the APK to `build\app\outputs\flutter-apk\app-release.apk`. Keep the application ID and signing certificate consistent for upgrade installation.

## Google Services Setup

Google sign-in and API access require a Google Cloud project and OAuth configuration.

1. Create or select a Google Cloud project and enable **Google Sheets API**. Enable **Google Drive API** if Drive backups are required.
2. Configure the OAuth consent screen for the intended users. Drive backups use the `https://www.googleapis.com/auth/drive.file` scope.
3. Create an Android OAuth client for package `dev.pages.barath.pocketexpense` using the SHA-1 fingerprint of the certificate that signs the APK.
4. Add intended users to the consent-screen test-user configuration where applicable.
5. Install the configured app and use the Google connection action in the app's **Misc.** section.

Do not place OAuth secrets, tokens, or signing credentials in this repository. A spreadsheet that becomes inaccessible is not silently replaced; resolve access or use the app's explicit retry or destination actions.

## Export, Backup, and Restore Details

Local entry, browsing, search, and workbook export work without an internet connection. Google Sheets and Google Drive operations require network access and user authorization.

Local SQLite backup and restore use Android's system document picker. Google Drive backup upload, history listing, and restore are user-initiated. Restoring an older snapshot can discard transactions and settings created afterward, so create a backup before restoring and review the restored data before resuming synchronization.

Backups and exported files are not end-to-end encrypted by the app. Protect any destination where financial data is stored or shared.

## Technology

| Component | Use |
| --- | --- |
| Flutter and Dart | Android application and user interface |
| SQLite (`sqflite`) | On-device transactions, settings, reusable values, and synchronization queue |
| Google Sign-In and Google APIs | Optional Sheets synchronization and Drive backup |
| `excel` | Local `.xlsx` workbook generation |
| Android document picker and share sheet | User-selected backup files and export destinations |

## Privacy and Data Handling

Transaction details, reusable values, app settings, stable identifiers, deletion records, and synchronization queue metadata are stored in the app's SQLite database on the device. Google receives transaction fields and record metadata when the user connects and synchronizes a spreadsheet. Drive files are uploaded only when the user starts a backup and authorizes access. Exported files are shared through the destination selected by the user.

The app has no app-operated backend, advertising, or analytics collection. Google processes information sent to its services under Google's own terms. Treat spreadsheets, backups, and exported files as personal financial data.

## Known Limitations

- Google Sheets and Drive operations require OAuth configuration, API access, and network connectivity.
- Sheets synchronization is foreground-triggered; it is not a continuous background service.
- Restoring a historical database replaces local state and pauses Sheets synchronization for review.
- Release signing requires a configured external keystore.
- Historical data import and expanded financial analytics are future plans, not v3.0.0 features.
- No Google Play listing is configured for this project.

## License and Copyright

No license file or license terms are specified in this repository. Unless the copyright holder grants permission, the source should not be assumed to be available for reuse, modification, or redistribution.

Copyright © 2026 Barath M · Chennai, Tamil Nadu, India.

## Links

- [GitHub repository](https://github.com/barathraj0812/Pocket-Expense-Tracker)
- [GitHub Releases](https://github.com/barathraj0812/Pocket-Expense-Tracker/releases)
- [Latest release](https://github.com/barathraj0812/Pocket-Expense-Tracker/releases/latest)

