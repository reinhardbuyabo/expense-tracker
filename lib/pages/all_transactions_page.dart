import 'package:expense_tracker/database/expense_database.dart';
import 'package:expense_tracker/helper/helper_functions.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AllTransactionsPage extends StatelessWidget {
  const AllTransactionsPage({super.key});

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
            return ListTile(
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
            );
          },
        );
      },
    );
  }
}
