# Expense Tracker

A minimal, local-first personal finance tracker built with Flutter. Track income and expenses, view monthly trends, and navigate by calendar — all persisted on-device with no accounts or cloud sync required.

## Features

- **Splash screen** — Branded launch with app icon and fade-in animation (3s)
- **Calendar-first dashboard** — See your transactions at a glance with the default calendar view; current date auto-selected
- **Dual tracking** — Record both expenses and income with full CRUD
- **Monthly bar charts** — Visualize spending and earning trends over time (12-month grid, horizontally scrollable)
- **Month filtering** — Drill into any month's transactions
- **Categories** — Organise transactions by predefined categories (Food, Transport, Bills, etc.)
- **Net balance** — Running balance of income minus expenses
- **Offline-first** — Everything stored locally via IsarDB; no internet required
- **Excalifont** — Hand-drawn font for a friendly, sketch-like aesthetic

## Tech Stack

| | |
|---|---|
| **Language** | Dart 3.x |
| **Framework** | Flutter |
| **State** | Provider + ChangeNotifier |
| **Database** | Isar v3 (embedded NoSQL) |
| **Charts** | fl_chart |
| **Calendar** | table_calendar |
| **Font** | Excalifont (OFL-1.1) |

## Getting Started

### Prerequisites

- Flutter SDK 3.10+
- Dart SDK 3.10+

### Setup

```bash
# Clone the repository
git clone https://github.com/<your-org>/expense_tracker.git
cd expense_tracker

# Install dependencies
flutter pub get

# Generate Isar model code (after model changes)
dart run build_runner build

# Run on your platform
flutter run
```

### Running Tests

```bash
flutter test
```

## Project Structure

```
lib/
├── bar-graph/           # Bar chart components
│   ├── bar_graph.dart
│   └── individual_bar.dart
├── components/          # Shared widgets (list tiles, dialogs)
│   └── my_list_tile.dart
├── database/            # FinanceDatabase (ChangeNotifier + Isar)
│   └── finance_database.dart
├── helper/              # Formatting and utility functions
│   └── helper_functions.dart
├── models/              # Data models (Expense, Income, Categories)
│   ├── categories.dart
│   ├── expense.dart
│   ├── expense.g.dart   # Generated
│   ├── income.dart
│   └── income.g.dart    # Generated
├── pages/               # Screen-level widgets
│   ├── home_page.dart
│   ├── all_transactions_page.dart
│   ├── monthly_summary_page.dart
│   └── splash_page.dart
└── main.dart            # App entry point
```

## Roadmap

See [docs/PLAN.md](docs/PLAN.md) for the full implementation plan and progress checklist.

## License

MIT
