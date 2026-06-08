import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/operation.dart';

class OperationProvider with ChangeNotifier {
  List<DailyOperationModel> _operations = [];
  bool _isLoading = false;

  List<DailyOperationModel> get operations => _operations;
  bool get isLoading => _isLoading;

  OperationProvider() {
    loadOperations();
  }

  void loadOperations() {
    _isLoading = true;
    notifyListeners();
    final box = DatabaseService.operationsBox;
    _operations = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // ترتيب تنازلي الأحدث أولاً
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addOperation(DailyOperationModel operation) async {
    final box = DatabaseService.operationsBox;
    await box.put(operation.id, operation);
    loadOperations();
  }

  Future<void> deleteOperation(String id) async {
    final box = DatabaseService.operationsBox;
    await box.delete(id);
    loadOperations();
  }

  // تصفية العمليات حسب النوع والتاريخ والبحث
  List<DailyOperationModel> filterOperations({
    String? type,
    DateTime? startDate,
    DateTime? endDate,
    String? query,
  }) {
    return _operations.where((op) {
      // الفلترة بالنوع
      if (type != null && type.isNotEmpty && type != 'الكل') {
        if (op.type != type) return false;
      }

      // الفلترة بالتاريخ
      if (startDate != null) {
        final start = DateTime(startDate.year, startDate.month, startDate.day);
        if (op.date.isBefore(start)) return false;
      }
      if (endDate != null) {
        final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
        if (op.date.isAfter(end)) return false;
      }

      // الفلترة بكلمة البحث
      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        final match = op.details.toLowerCase().contains(q) ||
            op.type.toLowerCase().contains(q);
        if (!match) return false;
      }

      return true;
    }).toList();
  }
}
