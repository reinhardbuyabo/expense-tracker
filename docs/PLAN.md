# Expense Tracker — Implementation Plan

## Legend

- [ ] Not started
- [/] In progress
- [x] Done

---

## Phase 1: Data Layer

### Branch: `feature/models`

- [ ] Create `lib/models/income.dart` (Isar collection: name, amount, date, category)
- [ ] Add `category` field (String) to `lib/models/expense.dart`
- [ ] Run `dart run build_runner build` to regenerate `.g.dart` files
- [ ] Create `lib/models/categories.dart` with predefined constants

### Branch: `feature/finance-database`

- [ ] Refactor `ExpenseDatabase` → `FinanceDatabase` (handles both Expense & Income)
- [ ] Add income CRUD methods (create, read, update, delete)
- [ ] Add `calculateMonthlyIncomeTotals()` and `calculateMonthlyExpenseTotals()`
- [ ] Add net balance getter
- [ ] Update provider in `main.dart`
- [ ] Write basic unit tests for CRUD operations

---

## Phase 2: Navigation & Calendar

### Branch: `feature/calendar-view`

- [ ] Add `table_calendar` dependency to `pubspec.yaml`
- [ ] Redesign `HomePage`: calendar at top, daily transaction list below
- [ ] Auto-select current date on load
- [ ] Mark dates with transactions using event dots
- [ ] Tapping a date filters the transaction list to that day
- [ ] Remove old bar-graph-as-default layout

### Branch: `feature/drawer-menu`

- [ ] Add `Drawer` with navigation items:
  - Dashboard (calendar view)
  - All Transactions (flat list, filterable)
  - Monthly Summary (bar graph)
  - Add Expense
  - Add Income
- [ ] Implement page switching via state or navigation
- [ ] Highlight active page in drawer

---

## Phase 3: UI & Polish

### Branch: `feature/excalifont`

- [ ] Download Excalifont `.ttf` from [excalidraw.com/excalifont](https://plus.excalidraw.com/excalifont)
- [ ] Place in `assets/fonts/`
- [ ] Register in `pubspec.yaml` under `fonts:`
- [ ] Set `fontFamily: 'Excalifont'` in `ThemeData`

### Branch: `feature/income-ui`

- [ ] Add income add/edit/delete dialogs
- [ ] Color-code list tiles: green for income, red for expense
- [ ] Add FAB or drawer option for "Add Income"
- [ ] Show net balance header on Dashboard

### Branch: `feature/month-picker`

- [ ] Add month picker to All Transactions and Monthly Summary pages
- [ ] Filter bar graph and list by selected month
- [ ] Show month label (e.g., "July 2026")

### Branch: `feature/categories`

- [ ] Define preset categories
- [ ] Add category dropdown in add/edit dialogs
- [ ] Show category chip on list tiles
- [ ] Optional: filter by category

---

## Release

- [ ] Final integration testing
- [ ] Verify all platforms (Android, iOS, web, macOS)
