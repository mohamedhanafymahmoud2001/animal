import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 6)
class ExpenseModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String category; // أعلاف، أدوية، تطعيمات، نقل، رواتب، صيانة، كهرباء، مياه، إيجارات، مصروفات أخرى

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final String notes;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.notes,
  });

  ExpenseModel copyWith({
    String? id,
    String? title,
    String? category,
    double? amount,
    DateTime? date,
    String? notes,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  /// قائمة فئات المصروفات الثابتة
  static const List<String> categories = [
    'أعلاف',
    'أدوية',
    'تطعيمات',
    'نقل',
    'رواتب',
    'صيانة',
    'كهرباء',
    'مياه',
    'إيجارات',
    'مصروفات أخرى',
  ];
}
