# Expense Tracker — Architecture

## Tech Stack

| Layer | Choice |
|-------|--------|
| Framework | Flutter (Dart) |
| State Management | Provider + ChangeNotifier |
| Local Database | Isar v3 (NoSQL, embedded) |
| Charts | fl_chart |
| Calendar | table_calendar |
| Font | Excalifont (Excalidraw hand-drawn) |
| Build | build_runner + isar_generator |

---

## Data Models

```
Expense (Isar Collection)
├── id: int (auto-increment)
├── name: String
├── amount: double
├── date: DateTime
└── category: String

Income (Isar Collection)
├── id: int (auto-increment)
├── name: String
├── amount: double
├── date: DateTime
└── category: String
```

Two separate collections rather than a single union type for clearer schema boundaries and independent querying.

---

## State Management

```
FinanceDatabase (ChangeNotifier)
├── _allExpenses: List<Expense>
├── _allIncomes: List<Income>
├── createExpense()
├── readExpenses()
├── updateExpense()
├── deleteExpense()
├── createIncome()
├── readIncomes()
├── updateIncome()
├── deleteIncome()
├── calculateMonthlyExpenseTotals()
├── calculateMonthlyIncomeTotals()
├── getBalance() // totalIncome - totalExpense
└── notifyListeners()
```

Provided via `ChangeNotifierProvider` at the app root in `main.dart`.

---

## Widget Tree

```
MyApp (MaterialApp)
└── HomePage (StatefulWidget)
    ├── Drawer
    │   ├── Dashboard
    │   ├── All Transactions
    │   ├── Monthly Summary
    │   └── Add Expense / Add Income
    └── Body (switches based on drawer selection)
        ├── CalendarView (default)
        │   ├── TableCalendar
        │   └── DailyTransactionList
        ├── AllTransactionsView
        │   ├── MonthPicker
        │   └── TransactionList
        └── MonthlySummaryView
            ├── MonthPicker
            └── MyBarGraph
                └── BarChart (fl_chart)
```

---

## Data Flow

1. `FinanceDatabase` reads both collections from Isar on init
2. UI reads via `Consumer<FinanceDatabase>` or `context.watch<FinanceDatabase>()`
3. Mutations (create/update/delete) → Isar write → re-read from Isar → `notifyListeners()` → UI rebuilds
4. Monthly totals computed by filtering `_allExpenses` / `_allIncomes` by year/month
5. Calendar events computed by grouping transactions by date

---

## Directory Layout

```
lib/
├── bar-graph/          # Bar chart components
│   ├── bar_graph.dart
│   └── individual_bar.dart
├── components/         # Reusable widgets
│   └── my_list_tile.dart
├── database/           # State + DB access
│   └── finance_database.dart
├── helper/             # Utility functions
│   └── helper_functions.dart
├── models/             # Data models
│   ├── categories.dart
│   ├── expense.dart
│   ├── expense.g.dart
│   ├── income.dart
│   └── income.g.dart
├── pages/              # Screen-level widgets
│   ├── home_page.dart
│   └── ...
└── main.dart           # App entry point
```
