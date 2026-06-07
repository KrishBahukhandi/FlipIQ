import 'package:flutter/foundation.dart';

import '../models/card_model.dart';
import '../services/database_service.dart';

/// Manages the cards belonging to a single deck (deck detail / editor).
class CardProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<CardModel> _cards = [];
  List<CardModel> get cards => _cards;

  void loadCards(String deckId) {
    _cards = _db.getCardsForDeck(deckId);
    notifyListeners();
  }

  Future<void> addCard(CardModel card) async {
    await _db.saveCard(card);
    loadCards(card.deckId);
  }

  Future<void> updateCard(CardModel card) async {
    await _db.saveCard(card);
    loadCards(card.deckId);
  }

  Future<void> deleteCard(CardModel card) async {
    await _db.deleteCard(card.id);
    loadCards(card.deckId);
  }

  /// Re-insert a previously deleted card (used by the swipe-to-delete undo).
  Future<void> restoreCard(CardModel card) async {
    await _db.saveCard(card);
    loadCards(card.deckId);
  }
}
