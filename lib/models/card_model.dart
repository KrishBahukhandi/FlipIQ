import 'package:hive/hive.dart';

part 'card_model.g.dart';

@HiveType(typeId: 1)
class CardModel extends HiveObject {
  @HiveField(0)
  String id; // UUID

  @HiveField(1)
  String deckId; // Foreign key → DeckModel.id

  @HiveField(2)
  String front; // Question text

  @HiveField(3)
  String back; // Answer text

  @HiveField(4)
  bool isKnown; // Mastered flag

  @HiveField(5)
  DateTime createdAt;

  CardModel({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    this.isKnown = false,
    required this.createdAt,
  });
}
