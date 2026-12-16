#  Finance Tracker

A Flutter personal finance tracker for recording daily income and expenses,
reviewing account totals, and understanding spending patterns. The interface is
designed for quick entry and clear summaries, with responsive layouts and
accessible labels.

## Features

- Animated welcome splash screen with a quick-start action and dashboard auto-entry.
- Add, edit, and delete income and expense transactions.
- Record a title, positive amount, category, and date for each transaction.
- Review available balance, total income, and total expenses on the dashboard.
- Search transactions by title or category and filter by type.
- View a six-month spending trend and expense breakdown by category.
- Save transactions locally on the device with `shared_preferences`.
- Use reactive GetX state management and named routes. No `setState` is used.

The initial dashboard is intentionally empty. Add transactions to populate
totals and charts. Amounts are currently displayed in US dollars; change the
currency formatting in `lib/utils/formatters.dart` if your product requires a
different currency.

## Requirements

- Flutter SDK compatible with Dart `^3.13.2`
- A supported Flutter target (Android, iOS, web, macOS, Windows, or Linux)

## Run the app

```sh
flutter pub get
flutter run
```

Run static analysis and tests:

```sh
flutter analyze
flutter test
```

## Project structure

```text
lib/
  app/
    routes/app_pages.dart          # Named route definitions
    theme/                         # Color palette, text styles, app theme
  controllers/
    transaction_controller.dart    # GetX state, totals, filtering, storage
  data/
    models/transaction_model.dart  # Transaction entity and JSON mapping
  utils/
    formatters.dart                # Currency, date, and category helpers
  views/
    splash_view.dart               # Animated welcome screen
    dashboard_view.dart            # Balance overview and spending trend
    transactions_view.dart         # Searchable and filterable activity list
    insights_view.dart             # Category expense visualization
    transaction_form_view.dart     # Create, edit, and delete flow
  widgets/                         # Reusable summaries, lists, and navigation
```

## Architecture

The application follows MVC responsibilities: `FinanceTransaction` is the model,
the GetX `TransactionController` owns application state and persistence, and
the screen widgets in `views/` render and collect user input. Shared visual
components live in `widgets/`; route names, palette, text styles, and theme are
kept in separate files under `app/`.

Transactions are serialized as JSON in the device's preferences under
`finance_tracker.transactions`. The app loads this data before showing the
dashboard. This is local-only storage and does not synchronize between devices
or provide a backup.

## Main dependencies

- [`get`](https://pub.dev/packages/get) — reactive state management and routing
- [`fl_chart`](https://pub.dev/packages/fl_chart) — spending charts
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) — local
  transaction persistence
# finance_tracker
