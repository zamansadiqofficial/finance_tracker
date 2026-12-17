# Pennywise Finance Tracker

Pennywise is a Flutter app for recording income and expenses, checking a
running balance, and understanding spending patterns. This guide explains the
project in plain language: what each screen does, where its data comes from,
how information moves through the app, and why each main technology is used.

## What the app can do

- Welcome users with an animated splash screen.
- Add, edit, and delete income and expense transactions.
- Give each transaction a title, amount, category, and date.
- Show available balance, income, expenses, and a six-month spending trend.
- Search transactions by title or category and filter by income or expense.
- Group expenses by category in a chart and readable list.
- Keep transaction data on the current device using local preferences.

The app starts with an empty account. Add a transaction to populate the totals
and charts. Amounts are displayed in US dollars; see
[`lib/utils/formatters.dart`](lib/utils/formatters.dart) to change the display
format. This is a local-only tracker: data is not synchronized to an account or
backed up online.

## Start the project

### Requirements

- Flutter SDK with Dart `^3.13.2`
- Android Studio, Xcode, VS Code, or another Flutter-compatible IDE
- An emulator, simulator, browser, or connected device

### Commands

```sh
flutter pub get
flutter run
```

Check the code and run the automated tests with:

```sh
flutter analyze
flutter test
```

## How information moves through the app

```text
User taps or types on a screen (views/)
                 |
                 v
TransactionFormView creates a FinanceTransaction (data/models/)
                 |
                 v
TransactionController adds, edits, or removes it
          |                       |
          v                       v
GetX observable state       JSON in SharedPreferences
          |
          v
Obx rebuilds dashboard, activity, and insights screens
```

1. `main.dart` initializes Flutter and opens `SharedPreferences`.
2. The app creates one `TransactionController` and loads saved transactions
   before displaying the welcome screen.
3. A view reads the controller's data. Views wrapped in `Obx` update
   automatically when an observable value changes.
4. The transaction form validates the user's input and creates a typed
   `FinanceTransaction` object.
5. The controller updates its observable transaction list, then converts that
   list to JSON and saves it locally. The dashboard totals, lists, and charts
   recalculate from the same list, so they stay in sync.
6. Opening an existing transaction passes that object through route arguments
   to the form. Saving updates it by ID; deleting removes it by ID.

## Screens: `lib/views/`

Each view is a screen. Screens ask the controller for data and send user
actions to it; reusable visual pieces are in `lib/widgets/`.

### `splash_view.dart` — Welcome screen

Displays the Pennywise introduction and animated wallet artwork. The
**Get started** button navigates to the dashboard immediately; a timer also
opens the dashboard if the user does not press the button. It does not read or
change transaction data.

### `dashboard_view.dart` — Financial overview

Reads the controller's balance, total income, total expenses, recent
transactions, and full transaction list. It builds the six-month bar chart
from expense records. The **Add transaction** button opens a blank form,
**See all** opens the activity screen, and tapping a recent transaction opens
that transaction in edit mode. The empty state offers a direct way to add the
first record.

### `transactions_view.dart` — Searchable activity

Reads the filtered transaction list from the controller. Search text updates
`searchQuery`; the chips update `selectedFilter`. The controller combines both
conditions and returns matching records. Tapping a row opens it for editing,
and the add button opens a blank form. When there are no matches, the screen
explains that the search or filter can be changed.

### `insights_view.dart` — Spending breakdown

Reads all transactions, keeps expenses, and groups their amounts by category.
The grouped totals feed the donut chart and the percentage list. This screen
does not save or modify transactions; it presents a summary of the same data
used by the dashboard and activity screen.

### `transaction_form_view.dart` — Add or edit

The form receives an optional transaction from the route. No transaction means
create mode; a transaction means edit mode and pre-fills the fields. It checks
the title and amount, lets the user choose income/expense, category, and date,
then asks the controller to add or update the record. In edit mode, the delete
action asks for confirmation before removing the record. Save and delete
feedback is shown with a snackbar.

## Other important files

### App setup, routes, and design

- `lib/main.dart` — Flutter entry point; loads local data before running the
  app and registers the shared controller.
- `lib/app/routes/app_pages.dart` — URL-like route names and the mapping from
  each route to its screen. The edit form receives its transaction as a route
  argument.
- `lib/app/theme/app_theme.dart` — Global Material 3 theme, form fields,
  navigation bar, chips, and floating action button styling.
- `lib/app/theme/app_colors.dart` — Shared palette for readable text, green
  brand elements, backgrounds, borders, and chart accents.
- `lib/app/theme/app_text_styles.dart` — Reusable heading, title, body, and
  caption typography.

### Data, state, and formatting

- `lib/data/models/transaction_model.dart` — Defines the `FinanceTransaction`
  data shape and converts a transaction to and from JSON. `TransactionType`
  distinguishes income from expenses.
- `lib/controllers/transaction_controller.dart` — The single source of truth
  for transaction state. It calculates totals, filters/searches entries,
  supplies recent activity, and reads/writes local JSON.
- `lib/utils/formatters.dart` — Shared money/date formatting and category
  icons, so those details look consistent across screens.

### Reusable visual components: `lib/widgets/`

- `app_bottom_nav.dart` — Bottom navigation to Home, Activity, and Insights.
- `empty_state.dart` — A consistent illustration, explanation, and optional
  action when a screen has no content.
- `section_header.dart` — Section title with an optional action such as
  **See all**.
- `summary_card.dart` — Income and expense totals used on the dashboard.
- `transaction_tile.dart` — A single transaction row used in recent activity
  and the full transaction list.

### Tests and configuration

- `test/widget_test.dart` — Checks the welcome/dashboard flow, adding a
  transaction, persistence, totals, search, filtering, editing, and deletion.
- `pubspec.yaml` — Flutter package metadata and dependency declarations.
- `analysis_options.yaml` — Dart/Flutter static-analysis and lint settings.

## Technologies and why they are used

- **Flutter and Dart** — Build the user interface once and run it on Android,
  iOS, web, desktop, and other supported Flutter platforms.
- **Material 3** — Supplies accessible, adaptable controls such as buttons,
  fields, chips, and the bottom navigation bar.
- **GetX (`get`)** — Provides named navigation and reactive state. `Obx`
  listens to observable controller values and rebuilds only the relevant UI;
  screens do not need to pass transaction state through multiple widget
  constructors.
- **`shared_preferences`** — Stores the small JSON transaction list on the
  device, avoiding a server or account requirement for this simple app. It is
  not encrypted storage and is not intended for sensitive banking credentials.
- **`fl_chart`** — Draws the dashboard spending trend and category breakdown
  from transaction totals.
- **`flutter_test`** — Provides widget and controller-level checks for the
  main user flows.
- **`flutter_lints`** — Helps catch common Dart and Flutter mistakes before
  they become runtime problems.

## Current limitations

- Transactions live only in this app's local preferences. Removing app data
  can remove them; there is no cloud sync, export, or backup.
- Data is not encrypted. Do not store bank login details or other secrets in
  this app.
- The currency symbol and formatting are currently US dollars.
- Charts summarize the saved records; they are not bank-connected or
  financial advice.
