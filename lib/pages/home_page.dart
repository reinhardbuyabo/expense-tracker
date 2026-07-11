import 'package:expense_tracker/database/expense_database.dart';
import 'package:expense_tracker/helper/helper_functions.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final db = context.read<FinanceDatabase>();
      db.readExpenses();
      db.readIncomes();
    });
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

    final expenses = db.allExpenses
        .where((e) => e.date.isAfter(dayStart.subtract(const Duration(seconds: 1))) && e.date.isBefore(dayEnd))
        .toList();

    final incomes = db.allIncomes
        .where((i) => i.date.isAfter(dayStart.subtract(const Duration(seconds: 1))) && i.date.isBefore(dayEnd))
        .toList();

    return [...expenses, ...incomes]
      ..sort((a, b) => (a as dynamic).date.compareTo((b as dynamic).date));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceDatabase>(
      builder: (context, db, child) {
        final transactionDates = _getTransactionDates(db);
        final dayTransactions = _getTransactionsForDate(db, _selectedDate);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Tracker'),
          ),
          body: Column(
            children: [
              TableCalendar(
                firstDay: DateTime(2020),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _focusedDate,
                selectedDayPredicate: (day) =>
                    isSameDay(_selectedDate, day),
                calendarFormat: _calendarFormat,
                onFormatChanged: (format) =>
                    setState(() => _calendarFormat = format),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDate = selectedDay;
                    _focusedDate = focusedDay;
                  });
                },
                eventLoader: (day) =>
                    transactionDates.contains(day) ? [1] : [],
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
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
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
                      final txn2 = txn as dynamic;
                      return ListTile(
                        leading: Icon(
                          isExpense ? Icons.arrow_upward : Icons.arrow_downward,
                          color: isExpense ? Colors.red : Colors.green,
                        ),
                        title: Text(txn2.name),
                        subtitle: Text(txn2.category.isNotEmpty ? txn2.category : ''),
                        trailing: Text(
                          '${isExpense ? '-' : '+'}${formatAmount((txn2.amount as double).abs())}',
                          style: TextStyle(
                            color: isExpense ? Colors.red : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
