import 'package:expense_tracker/database/expense_database.dart';
import 'package:expense_tracker/helper/helper_functions.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/models/income.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AllTransactionsPage extends StatelessWidget {
  const AllTransactionsPage({super.key});

  void _editExpense(BuildContext context, Expense expense) {
    final nameCtrl = TextEditingController(text: expense.name);
    final amtCtrl = TextEditingController(text: expense.amount.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(hintText: 'Name'),
            ),
            TextField(
              controller: amtCtrl,
              decoration: const InputDecoration(hintText: 'Amount'),
              keyboardType: TextInputType.number,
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
                  name: nameCtrl.text.isNotEmpty ? nameCtrl.text : expense.name,
                  amount: amtCtrl.text.isNotEmpty
                      ? convertStringToDouble(amtCtrl.text)
                      : expense.amount,
                  date: expense.date,
                  category: expense.category,
                );
                await context
                    .read<FinanceDatabase>()
                    .updateExpense(expense.id, updated);
              }
              nameCtrl.dispose();
              amtCtrl.dispose();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editIncome(BuildContext context, Income income) {
    final nameCtrl = TextEditingController(text: income.name);
    final amtCtrl = TextEditingController(text: income.amount.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Income'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(hintText: 'Name'),
            ),
            TextField(
              controller: amtCtrl,
              decoration: const InputDecoration(hintText: 'Amount'),
              keyboardType: TextInputType.number,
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
                  name: nameCtrl.text.isNotEmpty ? nameCtrl.text : income.name,
                  amount: amtCtrl.text.isNotEmpty
                      ? convertStringToDouble(amtCtrl.text)
                      : income.amount,
                  date: income.date,
                  category: income.category,
                );
                await context
                    .read<FinanceDatabase>()
                    .updateIncome(income.id, updated);
              }
              nameCtrl.dispose();
              amtCtrl.dispose();
            },
            child: const Text('Save'),
          ),
        ],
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
              await context
                  .read<FinanceDatabase>()
                  .deleteExpense(expense.id);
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
              await context
                  .read<FinanceDatabase>()
                  .deleteIncome(income.id);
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

        if (allExpenses.isEmpty && allIncomes.isEmpty) {
          return const Center(child: Text('No transactions yet'));
        }

        final transactions = <dynamic>[
          ...allExpenses,
          ...allIncomes,
        ]..sort((a, b) => (b as dynamic).date.compareTo((a as dynamic).date));

        return ListView.builder(
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final txn = transactions[index];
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
        );
      },
    );
  }
}
