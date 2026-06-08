import 'package:hive_flutter/hive_flutter.dart';
import '../../models/animal.dart';
import '../../models/pen.dart';
import '../../models/worker.dart';
import '../../models/finance.dart';
import '../../models/operation.dart';
import '../../models/settings.dart';
import '../../models/expense.dart';

class DatabaseService {
  static const String animalsBoxName = 'animals';
  static const String pensBoxName = 'pens';
  static const String workersBoxName = 'workers';
  static const String financeBoxName = 'finance';
  static const String operationsBoxName = 'operations';
  static const String settingsBoxName = 'settings';
  static const String expensesBoxName = 'expenses';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register TypeAdapters
    Hive.registerAdapter(AnimalModelAdapter());
    Hive.registerAdapter(PenModelAdapter());
    Hive.registerAdapter(WorkerModelAdapter());
    Hive.registerAdapter(FinanceModelAdapter());
    Hive.registerAdapter(DailyOperationModelAdapter());
    Hive.registerAdapter(SettingsModelAdapter());
    Hive.registerAdapter(ExpenseModelAdapter());

    // Open Boxes
    await Hive.openBox<AnimalModel>(animalsBoxName);
    await Hive.openBox<PenModel>(pensBoxName);
    await Hive.openBox<WorkerModel>(workersBoxName);
    await Hive.openBox<FinanceModel>(financeBoxName);
    await Hive.openBox<DailyOperationModel>(operationsBoxName);
    await Hive.openBox<SettingsModel>(settingsBoxName);
    await Hive.openBox<ExpenseModel>(expensesBoxName);

    // Initialize default settings if not exists
    final settingsBox = Hive.box<SettingsModel>(settingsBoxName);
    if (settingsBox.isEmpty) {
      await settingsBox.put('app_settings', SettingsModel(
        username: 'admin',
        password: '123',
        isFingerprintEnabled: false,
        isDarkMode: false,
        language: 'ar',
      ));
    }
  }

  // Getters for boxes
  static Box<AnimalModel> get animalsBox => Hive.box<AnimalModel>(animalsBoxName);
  static Box<PenModel> get pensBox => Hive.box<PenModel>(pensBoxName);
  static Box<WorkerModel> get workersBox => Hive.box<WorkerModel>(workersBoxName);
  static Box<FinanceModel> get financeBox => Hive.box<FinanceModel>(financeBoxName);
  static Box<DailyOperationModel> get operationsBox => Hive.box<DailyOperationModel>(operationsBoxName);
  static Box<SettingsModel> get settingsBox => Hive.box<SettingsModel>(settingsBoxName);
  static Box<ExpenseModel> get expensesBox => Hive.box<ExpenseModel>(expensesBoxName);
}
