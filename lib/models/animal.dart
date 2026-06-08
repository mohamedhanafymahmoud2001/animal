import 'package:hive/hive.dart';

part 'animal.g.dart';

@HiveType(typeId: 0)
class AnimalModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String nameOrNumber;

  @HiveField(2)
  final String category; // 'sheep' or 'goat'

  @HiveField(3)
  final String type; // e.g. نعيمي, نجدي, حري, عارضي, إلخ

  @HiveField(4)
  final int ageMonths;

  @HiveField(5)
  final String gender; // 'male' or 'female'

  @HiveField(6)
  final String color;

  @HiveField(7)
  final String healthStatus; // 'healthy' (سليم), 'sick' (مريض), 'treatment' (تحت العلاج)

  @HiveField(8)
  final double price;

  @HiveField(9)
  final DateTime addedDate;

  @HiveField(10)
  final String? imagePath;

  @HiveField(11)
  final String penName; // اسم الشبك الذي ينتمي إليه

  @HiveField(12)
  final String notes;

  @HiveField(13)
  final bool isSold;

  @HiveField(14)
  final bool isDead;

  @HiveField(15)
  final bool isSlaughtered;

  AnimalModel({
    required this.id,
    required this.nameOrNumber,
    required this.category,
    required this.type,
    required this.ageMonths,
    required this.gender,
    required this.color,
    required this.healthStatus,
    required this.price,
    required this.addedDate,
    this.imagePath,
    required this.penName,
    required this.notes,
    this.isSold = false,
    this.isDead = false,
    this.isSlaughtered = false,
  });

  AnimalModel copyWith({
    String? id,
    String? nameOrNumber,
    String? category,
    String? type,
    int? ageMonths,
    String? gender,
    String? color,
    String? healthStatus,
    double? price,
    DateTime? addedDate,
    String? imagePath,
    String? penName,
    String? notes,
    bool? isSold,
    bool? isDead,
    bool? isSlaughtered,
  }) {
    return AnimalModel(
      id: id ?? this.id,
      nameOrNumber: nameOrNumber ?? this.nameOrNumber,
      category: category ?? this.category,
      type: type ?? this.type,
      ageMonths: ageMonths ?? this.ageMonths,
      gender: gender ?? this.gender,
      color: color ?? this.color,
      healthStatus: healthStatus ?? this.healthStatus,
      price: price ?? this.price,
      addedDate: addedDate ?? this.addedDate,
      imagePath: imagePath ?? this.imagePath,
      penName: penName ?? this.penName,
      notes: notes ?? this.notes,
      isSold: isSold ?? this.isSold,
      isDead: isDead ?? this.isDead,
      isSlaughtered: isSlaughtered ?? this.isSlaughtered,
    );
  }
}
