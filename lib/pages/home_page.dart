import 'package:expense_tracker/database/expense_database.dart';
import 'package:expense_tracker/helper/helper_functions.dart';
import 'package:expense_tracker/models/categories.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/models/income.dart';
import 'package:expense_tracker/pages/all_transactions_page.dart';
import 'package:expense_tracker/pages/monthly_summary_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

enum AppPage { dashboard, allTransactions, monthlySummary }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  AppPage _currentPage = AppPage.dashboard;

  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  // dialog controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final db = context.read<FinanceDatabase>();
      db.readExpenses();
      db.readIncomes();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Set<DateTime> _getTransactionDates(FinanceDatabase db) {
    final dates = <DateTime>{};
    for (final e in db.allExpenses) {
      dates.add(DateTime(e.date.year, e.date.month, e.date.day));
    }
    for (final i in db.allIncomes) {
      dates.add(DateTime(i.date.year, i.date.month, i.date.day));
    }
    return dates;
  }

  List<dynamic> _getTransactionsForDate(FinanceDatabase db, DateTime date) {
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final expenses = db.allExpenses.where(
      (e) =>
          e.date.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
          e.date.isBefore(dayEnd),
    );

    final incomes = db.allIncomes.where(
      (i) =>
          i.date.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
          i.date.isBefore(dayEnd),
    );

    return [...expenses, ...incomes]
      ..sort((a, b) => (a as dynamic).date.compareTo((b as dynamic).date));
  }

  void _openAddExpenseDialog() {
    _nameController.clear();
    _amountController.clear();
    String selectedCategory = TransactionCategory.expenseCategories.first;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(hintText: 'Amount'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: TransactionCategory.expenseCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDialogState(
                  () => selectedCategory = v ?? selectedCategory,
                ),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_nameController.text.isNotEmpty &&
                    _amountController.text.isNotEmpty) {
                  Navigator.pop(ctx);
                  final expense = Expense(
                    name: _nameController.text,
                    amount: convertStringToDouble(_amountController.text),
                    date: _selectedDate,
                    category: selectedCategory,
                  );
                  await context.read<FinanceDatabase>().createExpense(expense);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddIncomeDialog() {
    _nameController.clear();
    _amountController.clear();
    String selectedCategory = TransactionCategory.incomeCategories.first;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Income'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(hintText: 'Amount'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: TransactionCategory.incomeCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDialogState(
                  () => selectedCategory = v ?? selectedCategory,
                ),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_nameController.text.isNotEmpty &&
                    _amountController.text.isNotEmpty) {
                  Navigator.pop(ctx);
                  final income = Income(
                    name: _nameController.text,
                    amount: convertStringToDouble(_amountController.text),
                    date: _selectedDate,
                    category: selectedCategory,
                  );
                  await context.read<FinanceDatabase>().createIncome(income);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditExpenseDialog(Expense expense) {
    _nameController.text = expense.name;
    _amountController.text = expense.amount.toString();
    String selectedCategory = expense.category.isNotEmpty
        ? expense.category
        : TransactionCategory.expenseCategories.first;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(hintText: 'Amount'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: TransactionCategory.expenseCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDialogState(
                  () => selectedCategory = v ?? selectedCategory,
                ),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _nameController.clear();
                _amountController.clear();
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_nameController.text.isNotEmpty ||
                    _amountController.text.isNotEmpty) {
                  Navigator.pop(ctx);
                  final updated = Expense(
                    name: _nameController.text.isNotEmpty
                        ? _nameController.text
                        : expense.name,
                    amount: _amountController.text.isNotEmpty
                        ? convertStringToDouble(_amountController.text)
                        : expense.amount,
                    date: expense.date,
                    category: selectedCategory,
                  );
                  await context.read<FinanceDatabase>().updateExpense(
                    expense.id,
                    updated,
                  );
                  _nameController.clear();
                  _amountController.clear();
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditIncomeDialog(Income income) {
    _nameController.text = income.name;
    _amountController.text = income.amount.toString();
    String selectedCategory = income.category.isNotEmpty
        ? income.category
        : TransactionCategory.incomeCategories.first;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Income'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(hintText: 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(hintText: 'Amount'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: TransactionCategory.incomeCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDialogState(
                  () => selectedCategory = v ?? selectedCategory,
                ),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _nameController.clear();
                _amountController.clear();
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_nameController.text.isNotEmpty ||
                    _amountController.text.isNotEmpty) {
                  Navigator.pop(ctx);
                  final updated = Income(
                    name: _nameController.text.isNotEmpty
                        ? _nameController.text
                        : income.name,
                    amount: _amountController.text.isNotEmpty
                        ? convertStringToDouble(_amountController.text)
                        : income.amount,
                    date: income.date,
                    category: selectedCategory,
                  );
                  await context.read<FinanceDatabase>().updateIncome(
                    income.id,
                    updated,
                  );
                  _nameController.clear();
                  _amountController.clear();
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _openDeleteExpenseDialog(Expense expense) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: Text('Delete "${expense.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<FinanceDatabase>().deleteExpense(expense.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openDeleteIncomeDialog(Income income) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Income?'),
        content: Text('Delete "${income.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<FinanceDatabase>().deleteIncome(income.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceDatabase>(
      builder: (context, db, child) {
        return Scaffold(
          appBar: AppBar(title: Text(_appBarTitle)),
          drawer: Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Expense Tracker',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Net: ${formatAmount(db.getNetBalance())}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Dashboard'),
                  selected: _currentPage == AppPage.dashboard,
                  onTap: () {
                    setState(() => _currentPage = AppPage.dashboard);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.list),
                  title: const Text('All Transactions'),
                  selected: _currentPage == AppPage.allTransactions,
                  onTap: () {
                    setState(() => _currentPage = AppPage.allTransactions);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bar_chart),
                  title: const Text('Monthly Summary'),
                  selected: _currentPage == AppPage.monthlySummary,
                  onTap: () {
                    setState(() => _currentPage = AppPage.monthlySummary);
                    Navigator.pop(context);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.remove_circle_outline,
                    color: Colors.red,
                  ),
                  title: const Text('Add Expense'),
                  onTap: () {
                    Navigator.pop(context);
                    _openAddExpenseDialog();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.green,
                  ),
                  title: const Text('Add Income'),
                  onTap: () {
                    Navigator.pop(context);
                    _openAddIncomeDialog();
                  },
                ),
              ],
            ),
          ),
          body: _buildBody(db),
        );
      },
    );
  }

  String get _appBarTitle {
    switch (_currentPage) {
      case AppPage.dashboard:
        return 'Dashboard';
      case AppPage.allTransactions:
        return 'All Transactions';
      case AppPage.monthlySummary:
        return 'Monthly Summary';
    }
  }

  Widget _buildBody(FinanceDatabase db) {
    switch (_currentPage) {
      case AppPage.dashboard:
        return _buildDashboard(db);
      case AppPage.allTransactions:
        return const AllTransactionsPage();
      case AppPage.monthlySummary:
        return const MonthlySummaryPage();
    }
  }

  Widget _buildDashboard(FinanceDatabase db) {
    final transactionDates = _getTransactionDates(db);
    final dayTransactions = _getTransactionsForDate(db, _selectedDate);

    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime(2020),
          lastDay: DateTime.now().add(const Duration(days: 365)),
          focusedDay: _focusedDate,
          selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
          calendarFormat: _calendarFormat,
          onFormatChanged: (format) => setState(() => _calendarFormat = format),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDate = selectedDay;
              _focusedDate = focusedDay;
            });
          },
          eventLoader: (day) => transactionDates.contains(day) ? [1] : [],
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              shape: BoxShape.circle,
            ),
            markerDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.tertiary,
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: const HeaderStyle(
            formatButtonVisible: true,
            titleCentered: true,
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('EEEE, MMM d').format(_selectedDate),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Net: ${formatAmount(db.getNetBalance())}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        if (dayTransactions.isEmpty)
          const Expanded(
            child: Center(child: Text('No transactions for this day')),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: dayTransactions.length,
              itemBuilder: (context, index) {
                final txn = dayTransactions[index];
                final isExpense = txn is Expense;
                return Slidable(
                  endActionPane: ActionPane(
                    motion: const StretchMotion(),
                    children: [
                      SlidableAction(
                        onPressed: (_) => isExpense
                            ? _openEditExpenseDialog(txn)
                            : _openEditIncomeDialog(txn),
                        icon: Icons.settings,
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      SlidableAction(
                        onPressed: (_) => isExpense
                            ? _openDeleteExpenseDialog(txn)
                            : _openDeleteIncomeDialog(txn),
                        icon: Icons.delete,
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: Icon(
                      isExpense ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isExpense ? Colors.red : Colors.green,
                    ),
                    title: Text(txn.name),
                    subtitle: Text(txn.category.isNotEmpty ? txn.category : ''),
                    trailing: Text(
                      '${isExpense ? '-' : '+'}${formatAmount((txn.amount as double).abs())}',
                      style: TextStyle(
                        color: isExpense ? Colors.red : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
