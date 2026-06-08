import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/finance.dart';

class FinanceProvider with ChangeNotifier {
  List<FinanceModel> _transactions = [];
  bool _isLoading = false;

  List<FinanceModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalIncome => _transactions
      .where((t) => t.type == 'income')
      .fold(0.0, (sum, item) => sum + item.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == 'expense')
      .fold(0.0, (sum, item) => sum + item.amount);

  double get netProfitOrLoss => totalIncome - totalExpense;

  FinanceProvider() {
    loadTransactions();
  }

  void loadTransactions() {
    _isLoading = true;
    notifyListeners();
    final box = DatabaseService.financeBox;
    _transactions = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // ترتيب تنازلي حسب التاريخ
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(FinanceModel transaction) async {
    final box = DatabaseService.financeBox;
    await box.put(transaction.id, transaction);
    loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    final box = DatabaseService.financeBox;
    await box.delete(id);
    loadTransactions();
  }

  // الحصول على مصروفات مجمعة شهرياً للرسم البياني
  Map<String, double> getMonthlyExpenses() {
    final Map<String, double> data = {};
    for (var tx in _transactions.where((t) => t.type == 'expense')) {
      final key = "${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}";
      data[key] = (data[key] ?? 0.0) + tx.amount;
    }
    return data;
  }

  // الحصول على إيرادات مجمعة شهرياً للرسم البياني
  Map<String, double> getMonthlyIncome() {
    final Map<String, double> data = {};
    for (var tx in _transactions.where((t) => t.type == 'income')) {
      final key = "${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}";
      data[key] = (data[key] ?? 0.0) + tx.amount;
    }
    return data;
  }

  // الحصول على المصروفات حسب التصنيف (أعلاف، أدوية، إلخ)
  Map<String, double> getCategoryExpenses() {
    final Map<String, double> data = {};
    for (var tx in _transactions.where((t) => t.type == 'expense')) {
      data[tx.category] = (data[tx.category] ?? 0.0) + tx.amount;
    }
    return data;
  }
}
