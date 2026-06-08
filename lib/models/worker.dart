import 'package:hive/hive.dart';

part 'worker.g.dart';

@HiveType(typeId: 2)
class WorkerModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String nationality;

  @HiveField(3)
  final String phone;

  @HiveField(4)
  final double salary;

  @HiveField(5)
  final String tasks;

  @HiveField(6)
  final DateTime hireDate;

  @HiveField(7)
  final String? imagePath;

  @HiveField(8)
  final double rating; // 1-5 stars

  @HiveField(9)
  final Map<String, bool> attendance; // 'YYYY-MM-DD' -> isPresent (حضور: true, غياب: false)

  @HiveField(10)
  final double expenses; // مصروفات العامل الخاصة

  WorkerModel({
    required this.id,
    required this.name,
    required this.nationality,
    required this.phone,
    required this.salary,
    required this.tasks,
    required this.hireDate,
    this.imagePath,
    this.rating = 5.0,
    required this.attendance,
    this.expenses = 0.0,
  });

  WorkerModel copyWith({
    String? id,
    String? name,
    String? nationality,
    String? phone,
    double? salary,
    String? tasks,
    DateTime? hireDate,
    String? imagePath,
    double? rating,
    Map<String, bool>? attendance,
    double? expenses,
  }) {
    return WorkerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nationality: nationality ?? this.nationality,
      phone: phone ?? this.phone,
      salary: salary ?? this.salary,
      tasks: tasks ?? this.tasks,
      hireDate: hireDate ?? this.hireDate,
      imagePath: imagePath ?? this.imagePath,
      rating: rating ?? this.rating,
      attendance: attendance ?? this.attendance,
      expenses: expenses ?? this.expenses,
    );
  }
}
