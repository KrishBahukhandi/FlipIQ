import 'package:hive/hive.dart';

part 'deck_model.g.dart';

@HiveType(typeId: 0)
class DeckModel extends HiveObject {
  @HiveField(0)
  String id; // UUID

  @HiveField(1)
  String title;

  @HiveField(2)
  String category;

  @HiveField(3)
  int colorIndex; // 0–5 (maps to AppColors.deckColors)

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime? lastStudied;

  DeckModel({
    required this.id,
    required this.title,
    required this.category,
    required this.colorIndex,
    required this.createdAt,
    this.lastStudied,
  });
}
