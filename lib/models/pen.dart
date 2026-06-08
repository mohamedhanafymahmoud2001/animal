import 'package:hive/hive.dart';

part 'pen.g.dart';

@HiveType(typeId: 1)
class PenModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String type; // الغنم الجنبة، الغنم الخلفة، البهم، المطافيل، الطليان، الرخال، الجفار، التيوس، العزل

  @HiveField(3)
  final int maxCapacity;

  @HiveField(4)
  final int currentCount;

  PenModel({
    required this.id,
    required this.name,
    required this.type,
    required this.maxCapacity,
    this.currentCount = 0,
  });

  PenModel copyWith({
    String? id,
    String? name,
    String? type,
    int? maxCapacity,
    int? currentCount,
  }) {
    return PenModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      currentCount: currentCount ?? this.currentCount,
    );
  }
}
