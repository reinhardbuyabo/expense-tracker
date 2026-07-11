# Expense Tracker — Architecture

## System Diagram

```mermaid
flowchart TD
    subgraph UI["Flutter UI Layer"]
        SP["Splash Page\n(3s, fade-in)"]
        CP["Calendar Page\n(table_calendar)"]
        AL["All Transactions\n(month-filtered list)"]
        MS["Monthly Summary\n(fl_chart bar graph)"]
        DR["Drawer Menu\n(navigation)"]
        DL["Dialogs\n(add / edit / delete)"]
    end

    subgraph STATE["State Management"]
        PR["Provider\n(ChangeNotifier)"]
        FD["FinanceDatabase\n(allExpenses + allIncomes)"]
    end

    subgraph DB["Persistence"]
        IS["Isar v3\n(embedded NoSQL)"]
        SC["Schemas\nExpenseSchema\nIncomeSchema"]
    end

    subgraph UTIL["Utilities"]
        HF["Helper Functions\n(formatAmount,\nconvertStringToDouble)"]
        CT["Constants\n(TransactionCategory)"]
        GF["Google Fonts\n(Excalifont)"]
    end

    UI -->|"context.read/watch"| PR
    PR --> FD
    FD -->|"write/read"| IS
    IS --> SC
    FD -->|"format / calculate"| HF
    DL -->|"category list"| CT
    CP --> GF
    AL --> GF
    MS --> GF
```

## Components

| Component | Technology | Responsibility |
|-----------|-----------|----------------|
| Splash Page | Flutter `AnimationController` | 3s branded entry with fade-in; navigates to HomePage |
| Calendar Page | `table_calendar` | Date selection, event dots, daily transaction feed |
| All Transactions | `ListView` + `flutter_slidable` | Flat list with month picker; swipe to edit/delete |
| Monthly Summary | `fl_chart` | Two horizontal bar graphs (12 bars, Jan–Dec) |
| Drawer Menu | Flutter `Drawer` | Page routing (Dashboard, All Tx, Summary); quick-add entry points |
| Dialogs | Flutter `AlertDialog` + `StatefulBuilder` | Create, edit, delete modals with category dropdown |
| FinanceDatabase | `ChangeNotifier` | Dual-collection CRUD, monthly aggregation, net balance |
| Isar v3 | Embedded NoSQL | On-device persistence; no network; no setup |
| Excalifont | OTF font asset | Hand-drawn aesthetic; set via `ThemeData.fontFamily` |

## Functional Data Flow

```
User Action (tap/swipe)
    → Provider rebuilds (notifyListeners)
    → FinanceDatabase (CRUD)
        → Isar writeTxn / query
    → Re-read from DB
    → notifyListeners
    → UI rebuilds via Consumer
```

---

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
├── SplashPage (3s, fade-in)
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
│   └── expense_database.dart
├── helper/             # Utility functions
│   └── helper_functions.dart
├── models/             # Data models
│   ├── categories.dart
│   ├── expense.dart / expense.g.dart
│   └── income.dart / income.g.dart
├── pages/              # Screen-level widgets
│   ├── home_page.dart
│   ├── all_transactions_page.dart
│   ├── monthly_summary_page.dart
│   └── splash_page.dart
└── main.dart           # App entry point
```
