import 'package:flutter/foundation.dart';

import '../models/deck_model.dart';
import '../services/database_service.dart';

/// Manages the list of decks plus search filtering.
class DeckProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<DeckModel> _decks = [];
  String _searchQuery = '';

  List<DeckModel> get decks => _decks;
  String get searchQuery => _searchQuery;

  List<DeckModel> get filteredDecks {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _decks;
    return _decks
        .where((d) =>
            d.title.toLowerCase().contains(q) ||
            d.category.toLowerCase().contains(q))
        .toList();
  }

  int get totalDecks => _decks.length;
  int get totalCards =>
      _decks.fold(0, (sum, d) => sum + _db.cardCount(d.id));

  void loadDecks() {
    _decks = _db.getAllDecks();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> saveDeck(DeckModel deck) async {
    await _db.saveDeck(deck);
    loadDecks();
  }

  Future<void> deleteDeck(String id) async {
    await _db.deleteDeck(id);
    loadDecks();
  }

  int cardCount(String deckId) => _db.cardCount(deckId);
  int masteredCount(String deckId) => _db.masteredCount(deckId);
}
