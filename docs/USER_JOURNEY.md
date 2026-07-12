# User Journey & Use Cases

**Document Version:** 1.0  
**Application:** Expense Tracker  
**Audience:** Stakeholders  
**Date:** July 2026

---

## Executive Summary

Expense Tracker is a local-first personal finance application that enables users to record, categorise, and review both income and expenses through a calendar-centric interface. The application requires no network connectivity, no user accounts, and no cloud synchronisation — all data persists on-device via an embedded Isar database. The primary interaction model centres on a calendar dashboard: users select a date, view that day's transactions, and perform CRUD operations through swipe gestures and dialog forms. A supplementary drawer provides access to a flat transaction list (filterable by month), a monthly bar-chart summary, and quick-add entry points for both income and expense items.

---

## Target Personas

| Persona | Description | Primary Goal |
|---------|-------------|--------------|
| **Individual** | A salaried professional tracking personal spending | Quickly log daily expenses and reconcile against income |
| **Freelancer** | A contract worker with irregular income | Record both project income and business expenses in one place |
| **Student** | A budget-conscious student managing a fixed allowance | Monitor daily spending against a monthly budget |

---

## Use Case Map

```
                     ┌─────────────────────────────┐
                     │     Splash Screen            │
                     │  (3s branded fade-in)        │
                     └──────────┬──────────────────┘
                                │
                     ┌──────────▼──────────────────┐
                     │     Calendar Dashboard       │
                     │  (Default landing page)      │
                     └──────────┬──────────────────┘
                                │
              ┌─────────────────┼──────────────────────┐
              ▼                 ▼                      ▼
    ┌─────────────────┐ ┌──────────────┐ ┌──────────────────────┐
    │  Select Date     │ │  Add Tx      │ │  Swipe to Edit/Delete│
    │  (Tap on day)    │ │  (Via Drawer)│ │  (Slidable action)   │
    └─────────────────┘ └──────────────┘ └──────────────────────┘
              │
              ▼
    ┌─────────────────────┐
    │ View Daily Tx List  │
    │  (Income ↑ green,   │
    │   Expense ↓ red)    │
    └─────────────────────┘
```

---

## Use Cases

### UC-00: Launch & Splash

| Element | Detail |
|---------|--------|
| **Actor** | All personas |
| **Precondition** | App installed on device |
| **Trigger** | User taps the app icon |
| **Flow** | 1. App icon (expense icon) appears on home screen  
2. User taps icon → Splash screen loads with branded icon + "Expense Tracker" text  
3. 600ms fade-in animation plays  
4. After 3 seconds, auto-navigates to the Calendar Dashboard |
| **Postcondition** | FinanceDatabase initialised; Dashboard ready with today's date selected |

### UC-01: Record a Daily Expense

| Element | Detail |
|---------|--------|
| **Actor** | Individual, Student |
| **Precondition** | App installed, first launch completes DB initialisation |
| **Trigger** | User makes a purchase and wants to log it |
| **Flow** | 1. Open app → Calendar dashboard loads with today's date auto-selected  
2. Tap drawer menu → "Add Expense"  
3. Fill name, amount, select category (Food, Transport, etc.)  
4. Tap "Save"  
5. Expense appears in today's transaction list (red, with minus sign)  
6. Date marker dot appears on calendar |
| **Postcondition** | Expense persisted in IsarDB; net balance updated; calendar marked |
| **Alternative** | User may also tap a specific date first to assign expense to a past date |

### UC-02: Record Income

| Element | Detail |
|---------|--------|
| **Actor** | Freelancer, Individual |
| **Precondition** | App initialised |
| **Trigger** | User receives payment |
| **Flow** | 1. Open app → Drawer → "Add Income"  
2. Fill name, amount, select category (Salary, Freelance, etc.)  
3. Tap "Save"  
4. Income appears in today's list (green, with plus sign) |
| **Postcondition** | Income persisted; balance updated; calendar marked |

### UC-03: Review Transactions by Date

| Element | Detail |
|---------|--------|
| **Actor** | All personas |
| **Precondition** | At least one transaction exists |
| **Trigger** | User wants to see what happened on a specific day |
| **Flow** | 1. Calendar displays dots on dates with transactions  
2. Tap any date → Below calendar, the transaction list filters to that day  
3. Each item shows: type icon (up/down arrow), name, category, signed amount |
| **Postcondition** | User sees a chronological feed of that day's activity |

### UC-04: Edit an Existing Transaction

| Element | Detail |
|---------|--------|
| **Actor** | All personas |
| **Precondition** | Transaction exists |
| **Trigger** | User notices a typo or amount error |
| **Flow** | 1. Locate transaction on Dashboard or All Transactions page  
2. Swipe left on the item → "Settings" action appears  
3. Tap the gear icon → Edit dialog opens pre-filled with current values  
4. Modify name, amount, or category  
5. Tap "Save" → Changes persisted immediately |
| **Postcondition** | Transaction updated; graph and balance recalculated |

### UC-05: Delete a Transaction

| Element | Detail |
|---------|--------|
| **Actor** | All personas |
| **Precondition** | Transaction exists |
| **Trigger** | User wants to remove an accidentally added or duplicate entry |
| **Flow** | 1. Swipe left on the item → "Delete" action (red) appears  
2. Tap delete icon → Confirmation dialog: "Delete [name]?"  
3. Tap "Delete" → Record permanently removed from DB |
| **Postcondition** | Transaction deleted; graph and balance updated |

### UC-06: Browse All Transactions by Month

| Element | Detail |
|---------|--------|
| **Actor** | All personas |
| **Precondition** | Multiple transactions exist across different months |
| **Trigger** | User wants a bird's-eye view of a specific month's activity |
| **Flow** | 1. Drawer → "All Transactions"  
2. Default view shows current month's transactions, sorted newest-first  
3. Tap left/right arrows to navigate to previous or next months  
4. Month label updates (e.g. "June 2026") |
| **Postcondition** | User can audit all transactions for any given month |

### UC-07: View Monthly Bar Charts

| Element | Detail |
|---------|--------|
| **Actor** | Freelancer, Individual |
| **Precondition** | At least one month of data exists |
| **Trigger** | User wants to visualise spending/earning trends |
| **Flow** | 1. Drawer → "Monthly Summary"  
2. Two horizontal bar charts load: Expenses (red) and Income (green)  
3. Each chart shows 12 bars (Jan–Dec) for the current year  
4. Scroll horizontally if bars overflow the screen  
5. Missing months display as empty (zero-height) bars |
| **Postcondition** | User can compare monthly income vs expense at a glance |

### UC-08: Monitor Net Balance

| Element | Detail |
|---------|--------|
| **Actor** | All personas |
| **Precondition** | Both income and expense records exist |
| **Trigger** | User checks financial standing |
| **Flow** | 1. Drawer header shows "Net: Ksh X.XX"  
2. Dashboard also shows "Net:" next to the selected date  
3. Balance = sum(all incomes) − sum(all expenses)  
4. Balance updates in real time after any create/edit/delete operation |
| **Postcondition** | User has a persistent real-time view of their financial position |

---

## Non-Functional Requirements Covered

| Requirement | Implementation |
|-------------|----------------|
| Offline-first | Isar embedded database; no network calls |
| Single-user | No auth, no sync, no multi-user |
| Low latency | CRUD operations complete in <50ms on device |
| Minimal UI | Calendar-first; three navigation destinations |
| Data privacy | Zero data leaves the device |
| Font licensing | Excalifont under OFL-1.1; no royalty obligations |

---

## Future Use Cases (Roadmap)

| Use Case | Description |
|----------|-------------|
| UC-09 — Budget limits | Set monthly spending caps per category; alert when exceeded |
| UC-10 — CSV export | Export transaction history as comma-separated values |
| UC-11 — Recurring transactions | Auto-create monthly bills or salary entries |
| UC-12 — Dark mode | Toggle between light and dark themes |
| UC-13 — Search | Full-text search across transaction names and categories |

---

## Appendix: Data Model Relationships

```
[Calendar Day] 1──N [Transaction]
                       ├── [Expense]  (name, amount, date, category)
                       └── [Income]   (name, amount, date, category)

[Transaction] N──1 [Category] (Food, Transport, Salary, etc.)
```

The calendar marks dates that contain at least one transaction. The monthly bar chart aggregates transactions by the `date` field grouped by `year * 12 + month` key.
