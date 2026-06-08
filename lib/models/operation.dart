import 'package:hive/hive.dart';

part 'operation.g.dart';

@HiveType(typeId: 4)
class DailyOperationModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type; // ولادة، نفوق، بيع، شراء، ذبح، تطعيم، علاج، نقل، مصروفات

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String? animalId; // الحيوان المرتبط بالعملية إن وجد

  @HiveField(4)
  final String? penId; // الشبك المرتبط بالعملية إن وجد (مثال: الشبك المنقول إليه أو الولادة فيه)

  @HiveField(5)
  final String details;

  @HiveField(6)
  final double? cost; // تكلفة مرتبطة بالعملية إن وجدت (مثل سعر بيع، تكلفة علاج، إلخ)

  DailyOperationModel({
    required this.id,
    required this.type,
    required this.date,
    this.animalId,
    this.penId,
    required this.details,
    this.cost,
  });

  DailyOperationModel copyWith({
    String? id,
    String? type,
    DateTime? date,
    String? animalId,
    String? penId,
    String? details,
    double? cost,
  }) {
    return DailyOperationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      date: date ?? this.date,
      animalId: animalId ?? this.animalId,
      penId: penId ?? this.penId,
      details: details ?? this.details,
      cost: cost ?? this.cost,
    );
  }
}
