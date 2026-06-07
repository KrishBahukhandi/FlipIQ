import 'package:hive/hive.dart';

part 'session_model.g.dart';

@HiveType(typeId: 2)
class StudySessionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String deckId;

  @HiveField(2)
  int totalCards;

  @HiveField(3)
  int knownCards;

  @HiveField(4)
  String mode; // "study" or "quiz"

  @HiveField(5)
  DateTime completedAt;

  StudySessionModel({
    required this.id,
    required this.deckId,
    required this.totalCards,
    required this.knownCards,
    required this.mode,
    required this.completedAt,
  });
}
