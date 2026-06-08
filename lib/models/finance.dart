import 'package:hive/hive.dart';

part 'finance.g.dart';

@HiveType(typeId: 3)
class FinanceModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type; // 'income' (إيراد) or 'expense' (مصروف)

  @HiveField(2)
  final String category; // أعلاف، أدوية، رواتب، نقل، مشتريات، مبيعات، أخرى

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final String description;

  FinanceModel({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.description,
  });

  FinanceModel copyWith({
    String? id,
    String? type,
    String? category,
    double? amount,
    DateTime? date,
    String? description,
  }) {
    return FinanceModel(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }
}
