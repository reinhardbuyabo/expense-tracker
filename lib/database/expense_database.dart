import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/models/income.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class FinanceDatabase extends ChangeNotifier {
  static late Isar isar;
  List<Expense> _allExpenses = [];
  List<Income> _allIncomes = [];

  // INITIALIZE DB
  static Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [ExpenseSchema, IncomeSchema],
      directory: dir.path,
    );
  }

  // GETTERS
  List<Expense> get allExpenses => _allExpenses;
  List<Income> get allIncomes => _allIncomes;

  // Backward-compat alias for existing callers
  List<Expense> get allExpense => _allExpenses;

  // --- EXPENSE CRUD ---

  Future<void> createExpense(Expense newExpense) async {
    await isar.writeTxn(() => isar.expenses.put(newExpense));
    readExpenses();
  }

  Future<void> readExpenses() async {
    final fetched = await isar.expenses.where().findAll();
    _allExpenses
      ..clear()
      ..addAll(fetched);
    notifyListeners();
  }

  Future<void> updateExpense(int id, Expense updated) async {
    updated.id = id;
    await isar.writeTxn(() => isar.expenses.put(updated));
    await readExpenses();
  }

  Future<void> deleteExpense(int id) async {
    await isar.writeTxn(() => isar.expenses.delete(id));
    await readExpenses();
  }

  // Backward-compat aliases for existing callers
  Future<void> createNewExpense(Expense e) => createExpense(e);
  Future<void> updateExpeense(int id, Expense e) => updateExpense(id, e);
  Future<void> deletedExpense(int id) => deleteExpense(id);

  // --- INCOME CRUD ---

  Future<void> createIncome(Income newIncome) async {
    await isar.writeTxn(() => isar.incomes.put(newIncome));
    readIncomes();
  }

  Future<void> readIncomes() async {
    final fetched = await isar.incomes.where().findAll();
    _allIncomes
      ..clear()
      ..addAll(fetched);
    notifyListeners();
  }

  Future<void> updateIncome(int id, Income updated) async {
    updated.id = id;
    await isar.writeTxn(() => isar.incomes.put(updated));
    await readIncomes();
  }

  Future<void> deleteIncome(int id) async {
    await isar.writeTxn(() => isar.incomes.delete(id));
    await readIncomes();
  }

  // --- MONTHLY CALCULATIONS ---

  Future<Map<int, double>> calculateMonthlyExpenseTotals() async {
    await readExpenses();
    return _computeMonthlyTotals(_allExpenses);
  }

  Future<Map<int, double>> calculateMonthlyIncomeTotals() async {
    await readIncomes();
    return _computeMonthlyIncomeTotals(_allIncomes);
  }

  // Backward-compat alias
  Future<Map<int, double>> calculateMonthlyTotals() =>
      calculateMonthlyExpenseTotals();

  double getNetBalance() {
    final totalIncome = _allIncomes.fold<double>(0, (s, i) => s + i.amount);
    final totalExpense = _allExpenses.fold<double>(0, (s, e) => s + e.amount);
    return totalIncome - totalExpense;
  }

  // --- START DATE HELPERS ---

  DateTime? get earliestDate {
    final dates = [
      if (_allExpenses.isNotEmpty)
        _allExpenses.map((e) => e.date).reduce(
              (a, b) => a.isBefore(b) ? a : b,
            ),
      if (_allIncomes.isNotEmpty)
        _allIncomes.map((e) => e.date).reduce(
              (a, b) => a.isBefore(b) ? a : b,
            ),
    ];
    if (dates.isEmpty) return null;
    return dates.reduce((a, b) => a.isBefore(b) ? a : b);
  }

  int getStartMonth() => earliestDate?.month ?? DateTime.now().month;

  int getStartYear() => earliestDate?.year ?? DateTime.now().year;

  // --- PRIVATE HELPERS ---

  Map<int, double> _computeMonthlyTotals(List<Expense> items) {
    final totals = <int, double>{};
    for (final item in items) {
      final key = item.date.year * 12 + item.date.month;
      totals[key] = (totals[key] ?? 0) + item.amount;
    }
    return totals;
  }

  Map<int, double> _computeMonthlyIncomeTotals(List<Income> items) {
    final totals = <int, double>{};
    for (final item in items) {
      final key = item.date.year * 12 + item.date.month;
      totals[key] = (totals[key] ?? 0) + item.amount;
    }
    return totals;
  }
}
