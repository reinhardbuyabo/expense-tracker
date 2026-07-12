# Expense Tracker — Implementation Plan

## Legend

- [ ] Not started
- [/] In progress
- [x] Done

---

## Phase 1: Data Layer

### Branch: `feature/models`

- [x] Create `lib/models/income.dart` (Isar collection: name, amount, date, category)
- [x] Add `category` field (String) to `lib/models/expense.dart`
- [x] Run `dart run build_runner build` to regenerate `.g.dart` files
- [x] Create `lib/models/categories.dart` with predefined constants

### Branch: `feature/finance-database`

- [x] Refactor `ExpenseDatabase` → `FinanceDatabase` (handles both Expense & Income)
- [x] Add income CRUD methods (create, read, update, delete)
- [x] Add `calculateMonthlyIncomeTotals()` and `calculateMonthlyExpenseTotals()`
- [x] Add net balance getter
- [x] Update provider in `main.dart`
- [ ] Write basic unit tests for CRUD operations

---

## Phase 2: Navigation & Calendar

### Branch: `feature/calendar-view`

- [x] Add `table_calendar` dependency to `pubspec.yaml`
- [x] Redesign `HomePage`: calendar at top, daily transaction list below
- [x] Auto-select current date on load
- [x] Mark dates with transactions using event dots
- [x] Tapping a date filters the transaction list to that day
- [x] Remove old bar-graph-as-default layout

### Branch: `feature/drawer-menu`

- [x] Add `Drawer` with navigation items:
  - Dashboard (calendar view)
  - All Transactions (flat list, filterable)
  - Monthly Summary (bar graph)
  - Add Expense
  - Add Income
- [x] Implement page switching via state or navigation
- [x] Highlight active page in drawer

---

## Phase 3: UI & Polish

### Branch: `feature/excalifont`

- [x] Download Excalifont `.ttf`
- [x] Place in `assets/fonts/`
- [x] Register in `pubspec.yaml` under `fonts:`
- [x] Set `fontFamily: 'Excalifont'` in `ThemeData`

### Branch: `feature/income-ui`

- [x] Add income add/edit/delete dialogs
- [x] Color-code list tiles: green for income, red for expense
- [x] Add drawer option for "Add Income"
- [x] Show net balance header on Dashboard
- [x] Add Slidable edit/delete actions on all transaction lists

### Branch: `feature/month-picker`

- [x] Add month picker to All Transactions page
- [x] Filter list by selected month
- [x] Show month label (e.g., "July 2026")

### Branch: `feature/categories`

- [x] Define preset categories
- [x] Add category dropdown in add/edit dialogs
- [x] Show category label on list tiles

### Branch: `feature/fix-bar-graph-labels`

- [x] Show all 12 months (Jan–Dec) in bar graph
- [x] Replace single-letter labels with full short names
- [x] Add horizontal scroll to bar graphs
- [x] Add launcher icons via `flutter_launcher_icons`
- [x] Create splash screen with fade-in animation
- [x] Rename app display name to "Expense Tracker" across all platforms

---

## Release

- [ ] Final integration testing
- [ ] Verify all platforms (Android, iOS, web, macOS)
