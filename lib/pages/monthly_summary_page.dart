import 'package:expense_tracker/bar-graph/bar_graph.dart';
import 'package:expense_tracker/database/expense_database.dart';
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
    final now = DateTime.now();
    final currentYear = now.year;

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

        // 12 bars, one per month of the current year
        List<double> summary(Map<int, double> totals) =>
            List.generate(12, (i) => totals[currentYear * 12 + (i + 1)] ?? 0.0);

        final expenseSummary = summary(expenseTotals);
        final incomeSummary = summary(incomeTotals);

        Widget barGraph(List<double> data, Color color) => SizedBox(
          height: 150,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 12 * 48.0, // 48px per bar
              child: MyBarGraph(monthlySummary: data, barColor: color),
            ),
          ),
        );

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Expenses — $currentYear',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              barGraph(expenseSummary, Colors.red),
              const SizedBox(height: 24),
              Text(
                'Income — $currentYear',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              barGraph(incomeSummary, Colors.green),
            ],
          ),
        );
      },
    );
  }
}
