import 'package:flutter/material.dart';
import '../core/database/database_service.dart';
import '../models/animal.dart';
import '../models/finance.dart';
import '../models/operation.dart';

class AnimalProvider with ChangeNotifier {
  List<AnimalModel> _animals = [];
  bool _isLoading = false;

  List<AnimalModel> get animals => _animals;
  bool get isLoading => _isLoading;

  // Category Translation Helper
  static const Map<String, String> categoryNames = {
    'sheep': 'غنم',
    'goat': 'معزا',
    'camel': 'إبل',
    'horse': 'خيل',
    'cow': 'بقر',
  };

  static String getCategoryLabel(String category) {
    return categoryNames[category] ?? category;
  }

  // Active animals of a specific category
  List<AnimalModel> getActiveByCategory(String category) {
    return _animals
        .where((a) => a.category == category && !a.isSold && !a.isDead && !a.isSlaughtered)
        .toList();
  }

  int totalActiveByCategory(String category) {
    return getActiveByCategory(category).length;
  }

  // Distinct active categories present in active animals
  List<String> get activeCategories {
    return _animals
        .where((a) => !a.isSold && !a.isDead && !a.isSlaughtered)
        .map((a) => a.category)
        .toSet()
        .toList();
  }

  // Active animals (not sold, dead or slaughtered) - Kept for backward compatibility
  List<AnimalModel> get activeSheep => getActiveByCategory('sheep');
  List<AnimalModel> get activeGoats => getActiveByCategory('goat');

  // Statistics counters
  int get totalActiveSheep => activeSheep.length;
  int get totalActiveGoats => activeGoats.length;
  int get totalActive => _animals.where((a) => !a.isSold && !a.isDead && !a.isSlaughtered).length;
  int get totalSold => _animals.where((a) => a.isSold).length;
  int get totalDead => _animals.where((a) => a.isDead).length;
  int get totalSlaughtered => _animals.where((a) => a.isSlaughtered).length;

  AnimalProvider() {
    loadAnimals();
  }

  void loadAnimals() {
    _isLoading = true;
    notifyListeners();
    final box = DatabaseService.animalsBox;
    _animals = box.values.toList();
    _isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SINGLE OPERATIONS
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> addAnimal(AnimalModel animal) async {
    final box = DatabaseService.animalsBox;
    await box.put(animal.id, animal);

    // Log daily operation (purchase / addition)
    final opId = DateTime.now().millisecondsSinceEpoch.toString();
    await DatabaseService.operationsBox.put(opId, DailyOperationModel(
      id: opId,
      type: animal.price > 0 ? 'شراء' : 'إضافة',
      date: animal.addedDate,
      animalId: animal.id,
      details: 'إضافة حيوان جديد: ${animal.nameOrNumber} (${getCategoryLabel(animal.category)} - ${animal.type}) في شبك ${animal.penName}',
      cost: animal.price,
    ));

    // If there is a price, log as expense in finance
    if (animal.price > 0) {
      final finId = (DateTime.now().millisecondsSinceEpoch + 1).toString();
      await DatabaseService.financeBox.put(finId, FinanceModel(
        id: finId,
        type: 'expense',
        category: 'مشتريات',
        amount: animal.price,
        date: animal.addedDate,
        description: 'شراء حيوان جديد رقم: ${animal.nameOrNumber}',
      ));
    }

    loadAnimals();
  }

  Future<void> addAnimalsBulk(List<AnimalModel> animals, {required double pricePerHead}) async {
    if (animals.isEmpty) return;

    final box = DatabaseService.animalsBox;
    for (var animal in animals) {
      await box.put(animal.id, animal);
    }

    final sample = animals.first;
    final count = animals.length;
    final totalPrice = pricePerHead * count;
    final categoryLabel = getCategoryLabel(sample.category);

    // Log daily operation (purchase / addition)
    final opId = DateTime.now().millisecondsSinceEpoch.toString();
    await DatabaseService.operationsBox.put(opId, DailyOperationModel(
      id: opId,
      type: totalPrice > 0 ? 'شراء' : 'إضافة',
      date: sample.addedDate,
      animalId: sample.id,
      details: 'إضافة دفعة حلال جديدة: عدد $count من $categoryLabel (${sample.type}) في شبك ${sample.penName}',
      cost: totalPrice,
    ));

    // If there is a price, log as expense in finance
    if (totalPrice > 0) {
      final finId = (DateTime.now().millisecondsSinceEpoch + 1).toString();
      await DatabaseService.financeBox.put(finId, FinanceModel(
        id: finId,
        type: 'expense',
        category: 'مشتريات',
        amount: totalPrice,
        date: sample.addedDate,
        description: 'شراء دفعة حلال جديدة: عدد $count من $categoryLabel، بسعر $pricePerHead ريال للرأس',
      ));
    }

    loadAnimals();
  }

  Future<void> updateAnimal(AnimalModel animal) async {
    final box = DatabaseService.animalsBox;
    await box.put(animal.id, animal);
    loadAnimals();
  }

  Future<void> deleteAnimal(String id) async {
    final box = DatabaseService.animalsBox;
    await box.delete(id);
    loadAnimals();
  }

  // Record Sale
  Future<void> sellAnimal({
    required String id,
    required double price,
    required DateTime date,
    required String details,
  }) async {
    final box = DatabaseService.animalsBox;
    final animal = box.get(id);
    if (animal != null) {
      final updated = animal.copyWith(isSold: true, price: price);
      await box.put(id, updated);

      // Save finance entry
      final finId = DateTime.now().millisecondsSinceEpoch.toString();
      await DatabaseService.financeBox.put(finId, FinanceModel(
        id: finId,
        type: 'income',
        category: 'مبيعات',
        amount: price,
        date: date,
        description: 'بيع ${getCategoryLabel(animal.category)} رقم: ${animal.nameOrNumber}. $details',
      ));

      // Save operation log
      final opId = (DateTime.now().millisecondsSinceEpoch + 1).toString();
      await DatabaseService.operationsBox.put(opId, DailyOperationModel(
        id: opId,
        type: 'بيع',
        date: date,
        animalId: id,
        details: 'بيع حيوان رقم: ${animal.nameOrNumber} بقيمة $price. $details',
        cost: price,
      ));

      loadAnimals();
    }
  }

  // Record Death (النفوق)
  Future<void> recordDeath({
    required String id,
    required DateTime date,
    required String details,
  }) async {
    final box = DatabaseService.animalsBox;
    final animal = box.get(id);
    if (animal != null) {
      final updated = animal.copyWith(isDead: true, healthStatus: 'dead');
      await box.put(id, updated);

      // Save operation log
      final opId = DateTime.now().millisecondsSinceEpoch.toString();
      await DatabaseService.operationsBox.put(opId, DailyOperationModel(
        id: opId,
        type: 'نفوق',
        date: date,
        animalId: id,
        details: 'تسجيل نفوق حيوان رقم: ${animal.nameOrNumber}. السبب/ملاحظات: $details',
      ));

      loadAnimals();
    }
  }

  // Record Slaughter (الذبح)
  Future<void> recordSlaughter({
    required String id,
    required DateTime date,
    required String details,
  }) async {
    final box = DatabaseService.animalsBox;
    final animal = box.get(id);
    if (animal != null) {
      final updated = animal.copyWith(isSlaughtered: true);
      await box.put(id, updated);

      // Save operation log
      final opId = DateTime.now().millisecondsSinceEpoch.toString();
      await DatabaseService.operationsBox.put(opId, DailyOperationModel(
        id: opId,
        type: 'ذبح',
        date: date,
        animalId: id,
        details: 'تسجيل ذبح حيوان رقم: ${animal.nameOrNumber}. التفاصيل: $details',
      ));

      loadAnimals();
    }
  }

  // Transfer animal to another pen
  Future<void> transferPen({
    required String animalId,
    required String newPenName,
    required String oldPenName,
  }) async {
    final box = DatabaseService.animalsBox;
    final animal = box.get(animalId);
    if (animal != null) {
      final updated = animal.copyWith(penName: newPenName);
      await box.put(animalId, updated);

      // Save operation log
      final opId = DateTime.now().millisecondsSinceEpoch.toString();
      await DatabaseService.operationsBox.put(opId, DailyOperationModel(
        id: opId,
        type: 'نقل',
        date: DateTime.now(),
        animalId: animalId,
        details: 'نقل الحيوان رقم ${animal.nameOrNumber} من شبك ($oldPenName) إلى شبك ($newPenName)',
      ));

      loadAnimals();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BULK OPERATIONS
  // ─────────────────────────────────────────────────────────────────────────

  /// بيع مجموعة حيوانات دفعة واحدة
  Future<void> sellAnimalsBulk({
    required List<String> ids,
    required double totalPrice,
    required DateTime date,
    required String details,
  }) async {
    if (ids.isEmpty) return;
    final box = DatabaseService.animalsBox;
    final pricePerHead = totalPrice / ids.length;

    for (final id in ids) {
      final animal = box.get(id);
      if (animal != null) {
        await box.put(id, animal.copyWith(isSold: true, price: pricePerHead));
      }
    }

    // Single finance entry for the whole batch
    final finId = DateTime.now().millisecondsSinceEpoch.toString();
    await DatabaseService.financeBox.put(finId, FinanceModel(
      id: finId,
      type: 'income',
      category: 'مبيعات',
      amount: totalPrice,
      date: date,
      description: 'بيع جماعي: عدد ${ids.length} رأس. $details',
    ));

    // Single operation log
    final opId = (DateTime.now().millisecondsSinceEpoch + 1).toString();
    await DatabaseService.operationsBox.put(opId, DailyOperationModel(
      id: opId,
      type: 'بيع',
      date: date,
      details: 'بيع جماعي: عدد ${ids.length} رأس بإجمالي $totalPrice ريال. $details',
      cost: totalPrice,
    ));

    loadAnimals();
  }

  /// نفوق جماعي
  Future<void> recordDeathBulk({
    required List<String> ids,
    required DateTime date,
    required String details,
  }) async {
    if (ids.isEmpty) return;
    final box = DatabaseService.animalsBox;

    for (final id in ids) {
      final animal = box.get(id);
      if (animal != null) {
        await box.put(id, animal.copyWith(isDead: true, healthStatus: 'dead'));
      }
    }

    // Single operation log
    final opId = DateTime.now().millisecondsSinceEpoch.toString();
    await DatabaseService.operationsBox.put(opId, DailyOperationModel(
      id: opId,
      type: 'نفوق',
      date: date,
      details: 'نفوق جماعي: عدد ${ids.length} رأس. السبب: $details',
    ));

    loadAnimals();
  }

  /// ذبح جماعي
  Future<void> recordSlaughterBulk({
    required List<String> ids,
    required DateTime date,
    required String details,
  }) async {
    if (ids.isEmpty) return;
    final box = DatabaseService.animalsBox;

    for (final id in ids) {
      final animal = box.get(id);
      if (animal != null) {
        await box.put(id, animal.copyWith(isSlaughtered: true));
      }
    }

    // Single operation log
    final opId = DateTime.now().millisecondsSinceEpoch.toString();
    await DatabaseService.operationsBox.put(opId, DailyOperationModel(
      id: opId,
      type: 'ذبح',
      date: date,
      details: 'ذبح جماعي: عدد ${ids.length} رأس. $details',
    ));

    loadAnimals();
  }

  /// نقل جماعي بين الحظائر
  Future<void> transferPenBulk({
    required List<String> ids,
    required String newPenName,
  }) async {
    if (ids.isEmpty) return;
    final box = DatabaseService.animalsBox;
    String oldPenName = '';

    for (final id in ids) {
      final animal = box.get(id);
      if (animal != null) {
        oldPenName = animal.penName;
        await box.put(id, animal.copyWith(penName: newPenName));
      }
    }

    // Single operation log
    final opId = DateTime.now().millisecondsSinceEpoch.toString();
    await DatabaseService.operationsBox.put(opId, DailyOperationModel(
      id: opId,
      type: 'نقل',
      date: DateTime.now(),
      details: 'نقل جماعي: عدد ${ids.length} رأس من شبك ($oldPenName) إلى شبك ($newPenName)',
    ));

    loadAnimals();
  }

  /// تعديل جماعي
  Future<void> updateAnimalsBulk({
    required List<String> ids,
    String? penName,
    String? healthStatus,
    String? notes,
    String? category,
    String? type,
  }) async {
    if (ids.isEmpty) return;
    final box = DatabaseService.animalsBox;

    for (final id in ids) {
      final animal = box.get(id);
      if (animal != null) {
        await box.put(
          id,
          animal.copyWith(
            penName: penName,
            healthStatus: healthStatus,
            notes: notes != null ? '${animal.notes} | $notes'.trim() : null,
            category: category,
            type: type,
          ),
        );
      }
    }

    // Single operation log
    final opId = DateTime.now().millisecondsSinceEpoch.toString();
    final changesList = [
      if (penName != null) 'الشبك: $penName',
      if (healthStatus != null) 'الحالة الصحية: $healthStatus',
      if (category != null) 'الفئة: $category',
      if (notes != null) 'ملاحظات: $notes',
    ].join('، ');

    await DatabaseService.operationsBox.put(opId, DailyOperationModel(
      id: opId,
      type: 'تعديل',
      date: DateTime.now(),
      details: 'تعديل جماعي: عدد ${ids.length} رأس. التغييرات: $changesList',
    ));

    loadAnimals();
  }

  /// حذف جماعي
  Future<void> deleteAnimalsBulk(List<String> ids) async {
    if (ids.isEmpty) return;
    final box = DatabaseService.animalsBox;
    for (final id in ids) {
      await box.delete(id);
    }
    loadAnimals();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // FILTERING AND SEARCHING
  // ─────────────────────────────────────────────────────────────────────────

  List<AnimalModel> searchAndFilter({
    required String query,
    required String category,
    String? penName,
    String? healthStatus,
    String? gender,
    bool showArchive = false,
  }) {
    return _animals.where((animal) {
      // Category filter
      if (animal.category != category) return false;

      // Archive vs Active filter
      final isArchived = animal.isSold || animal.isDead || animal.isSlaughtered;
      if (showArchive && !isArchived) return false;
      if (!showArchive && isArchived) return false;

      // Query filter (name/number, type, color)
      if (query.isNotEmpty) {
        final q = query.toLowerCase();
        final match = animal.nameOrNumber.toLowerCase().contains(q) ||
            animal.type.toLowerCase().contains(q) ||
            animal.color.toLowerCase().contains(q);
        if (!match) return false;
      }

      // Pen filter
      if (penName != null && penName.isNotEmpty && penName != 'الكل') {
        if (animal.penName != penName) return false;
      }

      // Health status filter
      if (healthStatus != null && healthStatus.isNotEmpty && healthStatus != 'الكل') {
        if (animal.healthStatus != healthStatus) return false;
      }

      // Gender filter
      if (gender != null && gender.isNotEmpty && gender != 'الكل') {
        final isMaleQuery = gender == 'ذكور' || gender == 'male';
        final isFemaleQuery = gender == 'إناث' || gender == 'female';
        if (isMaleQuery && animal.gender != 'male') return false;
        if (isFemaleQuery && animal.gender != 'female') return false;
      }

      return true;
    }).toList();
  }
}
