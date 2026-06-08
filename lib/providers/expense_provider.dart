import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/expense.dart';

class ExpenseProvider with ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  bool _isLoading = false;

  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;

  ExpenseProvider() {
    loadExpenses();
  }

  void loadExpenses() {
    _isLoading = true;
    notifyListeners();
    final box = DatabaseService.expensesBox;
    _expenses = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await DatabaseService.expensesBox.put(expense.id, expense);
    loadExpenses();
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    await DatabaseService.expensesBox.put(expense.id, expense);
    loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    await DatabaseService.expensesBox.delete(id);
    loadExpenses();
  }

  // ─── إحصائيات ────────────────────────────────────────────────────────────

  double get totalExpenses =>
      _expenses.fold(0.0, (sum, e) => sum + e.amount);

  double get averageExpense =>
      _expenses.isEmpty ? 0.0 : totalExpenses / _expenses.length;

  int get totalCount => _expenses.length;

  /// توزيع المصروفات حسب الفئة
  Map<String, double> get categoryBreakdown {
    final Map<String, double> data = {};
    for (var e in _expenses) {
      data[e.category] = (data[e.category] ?? 0.0) + e.amount;
    }
    return data;
  }

  /// المصروفات الشهرية للرسم البياني
  Map<String, double> getMonthlyExpenses() {
    final Map<String, double> data = {};
    for (var e in _expenses) {
      final key = '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}';
      data[key] = (data[key] ?? 0.0) + e.amount;
    }
    return data;
  }

  // ─── فلترة ────────────────────────────────────────────────────────────────

  List<ExpenseModel> filterByDateRange(DateTime from, DateTime to) {
    return _expenses.where((e) {
      return !e.date.isBefore(from) && !e.date.isAfter(to);
    }).toList();
  }

  List<ExpenseModel> filterByCategory(String category) {
    if (category.isEmpty || category == 'الكل') return _expenses;
    return _expenses.where((e) => e.category == category).toList();
  }

  List<ExpenseModel> filterByDateAndCategory({
    required DateTime from,
    required DateTime to,
    String category = 'الكل',
  }) {
    return _expenses.where((e) {
      final inRange = !e.date.isBefore(from) && !e.date.isAfter(to);
      final matchCat = category == 'الكل' || e.category == category;
      return inRange && matchCat;
    }).toList();
  }

  /// إحصائيات فترة محددة
  double totalForDateRange(DateTime from, DateTime to, {String category = 'الكل'}) {
    return filterByDateAndCategory(from: from, to: to, category: category)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}
