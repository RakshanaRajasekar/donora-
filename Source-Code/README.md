# Donora — Donation Management App (Flutter & Dart)

An offline-first Android donation management application built with **Flutter**, **Dart**, and **Material 3** (`material_ui`).

## Features

- **Dashboard:** Verified total raised, monthly goal progress, KPI summary cards, 6-month giving trend chart, featured active campaigns, and recent donations.
- **Donations Ledger:** Full CRUD with search, status/frequency filters, payment method filter, quick preset amounts, anonymous giving, and instant status transitions (`Completed`, `Pending`, `Refunded`).
- **Digital Receipts:** Formatted tax receipt view with copy-to-clipboard and selectable text preview.
- **Campaign Management:** Create, edit, pause/complete, filter by category/status, track goal progress, donor counts, and urgent appeals.
- **Donor Directory:** Manage donor profiles, organizations, notes, giving tiers (`Champion`, `Patron`, `Supporter`, `New`), and full contribution history.
- **Insights & Analytics:** Monthly trend bar chart, cause distribution donut chart, payment method breakdown, repeat donor rate, and top supporter leaderboard.
- **Settings & Backup:** System/Light/Dark theme toggle, multi-currency support (`USD`, `INR`, `EUR`, `GBP`), organization profile editor, CSV ledger export, JSON backup export, demo data restore, and clear-all reset.
- **Local Persistence:** All data persists locally via `shared_preferences` in JSON format — no backend required.

## Run & Build

```powershell
cd greatest/Source-Code
flutter pub get
flutter analyze
flutter test
flutter run                     # Connected Android device or emulator
flutter build apk --release     # Release APK
flutter build appbundle --release # Release AAB for Play Store
```

## Project Identity

- **App Name:** Donora
- **Package ID:** `com.donora.app`
- **Version:** `1.0.0+1`
