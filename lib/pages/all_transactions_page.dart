import 'package:expense_tracker/database/expense_database.dart';
import 'package:expense_tracker/helper/helper_functions.dart';
import 'package:expense_tracker/models/categories.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/models/income.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AllTransactionsPage extends StatefulWidget {
  const AllTransactionsPage({super.key});

  @override
  State<AllTransactionsPage> createState() => _AllTransactionsPageState();
}

class _AllTransactionsPageState extends State<AllTransactionsPage> {
  DateTime _selectedMonth = DateTime.now();

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  bool _isInSelectedMonth(dynamic txn) {
    final d = txn.date as DateTime;
    return d.year == _selectedMonth.year && d.month == _selectedMonth.month;
  }

  void _editExpense(BuildContext context, Expense expense) {
    final nameCtrl = TextEditingController(text: expense.name);
    final amtCtrl = TextEditingController(text: expense.amount.toString());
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
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amtCtrl,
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
                nameCtrl.dispose();
                amtCtrl.dispose();
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (nameCtrl.text.isNotEmpty || amtCtrl.text.isNotEmpty) {
                  Navigator.pop(ctx);
                  final updated = Expense(
                    name: nameCtrl.text.isNotEmpty
                        ? nameCtrl.text
                        : expense.name,
                    amount: amtCtrl.text.isNotEmpty
                        ? convertStringToDouble(amtCtrl.text)
                        : expense.amount,
                    date: expense.date,
                    category: selectedCategory,
                  );
                  await context.read<FinanceDatabase>().updateExpense(
                    expense.id,
                    updated,
                  );
                }
                nameCtrl.dispose();
                amtCtrl.dispose();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _editIncome(BuildContext context, Income income) {
    final nameCtrl = TextEditingController(text: income.name);
    final amtCtrl = TextEditingController(text: income.amount.toString());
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
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amtCtrl,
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
                nameCtrl.dispose();
                amtCtrl.dispose();
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (nameCtrl.text.isNotEmpty || amtCtrl.text.isNotEmpty) {
                  Navigator.pop(ctx);
                  final updated = Income(
                    name: nameCtrl.text.isNotEmpty
                        ? nameCtrl.text
                        : income.name,
                    amount: amtCtrl.text.isNotEmpty
                        ? convertStringToDouble(amtCtrl.text)
                        : income.amount,
                    date: income.date,
                    category: selectedCategory,
                  );
                  await context.read<FinanceDatabase>().updateIncome(
                    income.id,
                    updated,
                  );
                }
                nameCtrl.dispose();
                amtCtrl.dispose();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteExpense(BuildContext context, Expense expense) {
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

  void _deleteIncome(BuildContext context, Income income) {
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
        final allExpenses = db.allExpenses;
        final allIncomes = db.allIncomes;

        final combined = <dynamic>[...allExpenses, ...allIncomes]
          ..sort((a, b) => (b as dynamic).date.compareTo((a as dynamic).date));

        final filtered = combined.where(_isInSelectedMonth).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _previousMonth,
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(_selectedMonth),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _nextMonth,
                  ),
                ],
              ),
            ),
            if (filtered.isEmpty)
              const Expanded(
                child: Center(child: Text('No transactions this month')),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final txn = filtered[index];
                    final isExpense = txn is Expense;
                    return Slidable(
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (_) => isExpense
                                ? _editExpense(context, txn)
                                : _editIncome(context, txn),
                            icon: Icons.settings,
                            backgroundColor: Colors.grey,
                            foregroundColor: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          SlidableAction(
                            onPressed: (_) => isExpense
                                ? _deleteExpense(context, txn)
                                : _deleteIncome(context, txn),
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
                        subtitle: Text(
                          '${DateFormat('MMM d, yyyy').format(txn.date)}${txn.category.isNotEmpty ? ' · ${txn.category}' : ''}',
                        ),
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
      },
    );
  }
}
