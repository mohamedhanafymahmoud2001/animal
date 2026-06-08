import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/finance.dart';
import '../models/worker.dart';

class WorkerProvider with ChangeNotifier {
  List<WorkerModel> _workers = [];
  bool _isLoading = false;

  List<WorkerModel> get workers => _workers;
  bool get isLoading => _isLoading;

  WorkerProvider() {
    loadWorkers();
  }

  void loadWorkers() {
    _isLoading = true;
    notifyListeners();
    final box = DatabaseService.workersBox;
    _workers = box.values.toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addWorker(WorkerModel worker) async {
    final box = DatabaseService.workersBox;
    await box.put(worker.id, worker);
    loadWorkers();
  }

  Future<void> updateWorker(WorkerModel worker) async {
    final box = DatabaseService.workersBox;
    final oldWorker = box.get(worker.id);
    await box.put(worker.id, worker);

    // إذا تغير اسم العامل، نقوم بتحديث الاسم في السجل المالي لجميع السلف والرواتب السابقة الخاصة به لضمان دقة التقارير
    if (oldWorker != null && oldWorker.name != worker.name) {
      final financeBox = DatabaseService.financeBox;
      for (var key in financeBox.keys) {
        final tx = financeBox.get(key);
        if (tx != null && (tx.category == 'سلف عمال' || tx.category == 'رواتب')) {
          if (tx.description.contains(oldWorker.name)) {
            final updatedDescription = tx.description.replaceAll(oldWorker.name, worker.name);
            await financeBox.put(key, tx.copyWith(description: updatedDescription));
          }
        }
      }
    }

    loadWorkers();
  }

  Future<void> deleteWorker(String id) async {
    final box = DatabaseService.workersBox;
    await box.delete(id);
    loadWorkers();
  }

  // تسجيل الحضور والغياب
  Future<void> recordAttendance(String workerId, DateTime date, bool isPresent) async {
    final box = DatabaseService.workersBox;
    final worker = box.get(workerId);
    if (worker != null) {
      final dateKey =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final attendanceCopy = Map<String, bool>.from(worker.attendance);
      attendanceCopy[dateKey] = isPresent;
      final updated = worker.copyWith(attendance: attendanceCopy);
      await box.put(workerId, updated);
      loadWorkers();
    }
  }

  // =====================================================
  // تسجيل سلفة للعامل - تُضاف تلقائياً في السجل المالي
  // =====================================================
  Future<void> addWorkerAdvance(
      String workerId, double amount, String reason, DateTime date) async {
    final box = DatabaseService.workersBox;
    final worker = box.get(workerId);
    if (worker != null) {
      final updated = worker.copyWith(expenses: worker.expenses + amount);
      await box.put(workerId, updated);

      final finId = 'adv_${DateTime.now().millisecondsSinceEpoch}';
      await DatabaseService.financeBox.put(
        finId,
        FinanceModel(
          id: finId,
          type: 'expense',
          category: 'سلف عمال',
          amount: amount,
          date: date,
          description: 'سلفة للعامل: ${worker.name} - السبب: $reason',
        ),
      );
      loadWorkers();
    }
  }

  // =====================================================
  // صرف راتب شهري للعامل - يُسجَّل تلقائياً في المالية
  // =====================================================
  Future<void> paySalary(
      String workerId, double amount, String monthLabel, DateTime date) async {
    final box = DatabaseService.workersBox;
    final worker = box.get(workerId);
    if (worker != null) {
      final updated = worker.copyWith(expenses: worker.expenses + amount);
      await box.put(workerId, updated);

      final finId = 'sal_${DateTime.now().millisecondsSinceEpoch}';
      await DatabaseService.financeBox.put(
        finId,
        FinanceModel(
          id: finId,
          type: 'expense',
          category: 'رواتب',
          amount: amount,
          date: date,
          description: 'راتب شهر $monthLabel للعامل: ${worker.name}',
        ),
      );
      loadWorkers();
    }
  }

  // للتوافق مع الكود القديم
  Future<void> addWorkerExpense(
      String workerId, double amount, String reason, DateTime date) async {
    await addWorkerAdvance(workerId, amount, reason, date);
  }

  // تحديث التقييم
  Future<void> updateRating(String workerId, double rating) async {
    final box = DatabaseService.workersBox;
    final worker = box.get(workerId);
    if (worker != null) {
      final updated = worker.copyWith(rating: rating);
      await box.put(workerId, updated);
      loadWorkers();
    }
  }

  // جلب عامل بالـ ID
  WorkerModel? getWorkerById(String id) {
    final box = DatabaseService.workersBox;
    return box.get(id);
  }

  // جلب كل العمليات المالية الخاصة بعامل معين
  List<FinanceModel> getWorkerFinanceHistory(String workerName) {
    final box = DatabaseService.financeBox;
    return box.values
        .where((tx) =>
            tx.description.contains(workerName) &&
            (tx.category == 'سلف عمال' || tx.category == 'رواتب'))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
