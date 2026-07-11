import 'package:expense_tracker/bar-graph/bar_graph.dart';
import 'package:expense_tracker/database/expense_database.dart';
import 'package:expense_tracker/helper/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MonthlySummaryPage extends StatefulWidget {
  const MonthlySummaryPage({super.key});

  @override
  State<MonthlySummaryPage> createState() => _MonthlySummaryPageState();
}

class _MonthlySummaryPageState extends State<MonthlySummaryPage> {
  Future<Map<int, double>>? _expenseTotalsFuture;
  Future<Map<int, double>>? _incomeTotalsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final db = context.read<FinanceDatabase>();
    _expenseTotalsFuture = db.calculateMonthlyExpenseTotals();
    _incomeTotalsFuture = db.calculateMonthlyIncomeTotals();
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<FinanceDatabase>();
    final startMonth = db.getStartMonth();
    final startYear = db.getStartYear();
    final now = DateTime.now();
    final monthCount = calculateMonthcount(
      startYear, startMonth, now.year, now.month,
    );

    return FutureBuilder(
      future: Future.wait([_expenseTotalsFuture!, _incomeTotalsFuture!]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: Text('Loading...'));
        }

        final expenseTotals = snapshot.data != null && snapshot.data!.isNotEmpty
            ? Map<int, double>.from(snapshot.data![0])
            : <int, double>{};
        final incomeTotals = snapshot.data != null && snapshot.data!.length > 1
            ? Map<int, double>.from(snapshot.data![1])
            : <int, double>{};

        final expenseSummary = List.generate(
          monthCount, (i) {
            final month = startMonth + i;
            final year = startYear + (month - 1) ~/ 12;
            final m = ((month - 1) % 12) + 1;
            return expenseTotals[year * 12 + m] ?? 0.0;
          },
        );

        final incomeSummary = List.generate(
          monthCount, (i) {
            final month = startMonth + i;
            final year = startYear + (month - 1) ~/ 12;
            final m = ((month - 1) % 12) + 1;
            return incomeTotals[year * 12 + m] ?? 0.0;
          },
        );

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Expenses',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: MyBarGraph(
                  monthlySummary: expenseSummary,
                  startMonth: startMonth,
                  barColor: Colors.red,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Income',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: MyBarGraph(
                  monthlySummary: incomeSummary,
                  startMonth: startMonth,
                  barColor: Colors.green,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
