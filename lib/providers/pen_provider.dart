import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../core/utils/notification_service.dart';
import '../models/pen.dart';

class PenProvider with ChangeNotifier {
  List<PenModel> _pens = [];
  bool _isLoading = false;

  List<PenModel> get pens => _pens;
  bool get isLoading => _isLoading;

  PenProvider() {
    loadPens();
  }

  Future<void> loadPens() async {
    _isLoading = true;
    notifyListeners();

    final pensBox = DatabaseService.pensBox;
    final animalsBox = DatabaseService.animalsBox;

    // Initialize default pens if box is empty
    if (pensBox.isEmpty) {
      final defaultTypes = [
        'الغنم الجنبة',
        'الغنم الخلفة',
        'البهم',
        'المطافيل',
        'الطليان',
        'الرخال',
        'الجفار',
        'التيوس',
        'العزل',
      ];
      int offset = 0;
      for (var type in defaultTypes) {
        final id = 'default_pen_${offset++}';
        await pensBox.put(id, PenModel(
          id: id,
          name: type,
          type: type,
          maxCapacity: 30, // سعة افتراضية
          currentCount: 0,
        ));
      }
    }

    // Calculate dynamic count of active animals in each pen
    final activeAnimals = animalsBox.values.where((a) => !a.isSold && !a.isDead && !a.isSlaughtered).toList();
    final penCounts = <String, int>{};
    for (var animal in activeAnimals) {
      penCounts[animal.penName] = (penCounts[animal.penName] ?? 0) + 1;
    }

    _pens = [];
    for (var pen in pensBox.values) {
      final count = penCounts[pen.name] ?? 0;
      
      // Update count in Hive if it changed
      if (pen.currentCount != count) {
        final updated = pen.copyWith(currentCount: count);
        await pensBox.put(pen.id, updated);
        pen = updated;
      }
      
      _pens.add(pen);

      // Check if pen is full and trigger local notification
      if (count >= pen.maxCapacity && pen.maxCapacity > 0) {
        NotificationService.showNotification(
          id: pen.id.hashCode,
          title: 'تنبيه: امتلاء الشبك!',
          body: 'الشبك "${pen.name}" وصل لسعته القصوى أو تجاوزها ($count/${pen.maxCapacity})',
        );
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPen(PenModel pen) async {
    final box = DatabaseService.pensBox;
    await box.put(pen.id, pen);
    await loadPens();
  }

  Future<void> updatePen(PenModel pen) async {
    final box = DatabaseService.pensBox;
    await box.put(pen.id, pen);
    await loadPens();
  }

  Future<void> deletePen(String id) async {
    final box = DatabaseService.pensBox;
    await box.delete(id);
    await loadPens();
  }
}
