import 'package:hive_flutter/hive_flutter.dart';

import '../models/card_model.dart';
import '../models/deck_model.dart';
import '../models/session_model.dart';
import '../utils/constants.dart';

/// Central Hive data layer — all CRUD for decks, cards and sessions.
///
/// Objects are stored keyed by their [id] so lookups and cascade deletes are
/// cheap. Deleting a deck cascades to its cards and sessions.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  late Box<DeckModel> _decks;
  late Box<CardModel> _cards;
  late Box<StudySessionModel> _sessions;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(DeckModelAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(CardModelAdapter());
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(StudySessionModelAdapter());
    }

    _decks = await Hive.openBox<DeckModel>(AppConstants.decksBox);
    _cards = await Hive.openBox<CardModel>(AppConstants.cardsBox);
    _sessions = await Hive.openBox<StudySessionModel>(AppConstants.sessionsBox);
  }

  // ---------------------------------------------------------------- Decks ----
  List<DeckModel> getAllDecks() {
    final decks = _decks.values.toList();
    decks.sort((a, b) {
      final aDate = a.lastStudied ?? a.createdAt;
      final bDate = b.lastStudied ?? b.createdAt;
      return bDate.compareTo(aDate); // most recently active first
    });
    return decks;
  }

  DeckModel? getDeck(String id) => _decks.get(id);

  Future<void> saveDeck(DeckModel deck) => _decks.put(deck.id, deck);

  /// Cascade delete: removes the deck plus all its cards and sessions.
  Future<void> deleteDeck(String deckId) async {
    final cardKeys = _cards.values
        .where((c) => c.deckId == deckId)
        .map((c) => c.id)
        .toList();
    await _cards.deleteAll(cardKeys);

    final sessionKeys = _sessions.values
        .where((s) => s.deckId == deckId)
        .map((s) => s.id)
        .toList();
    await _sessions.deleteAll(sessionKeys);

    await _decks.delete(deckId);
  }

  Future<void> markDeckStudied(String deckId) async {
    final deck = _decks.get(deckId);
    if (deck != null) {
      deck.lastStudied = DateTime.now();
      await deck.save();
    }
  }

  // ---------------------------------------------------------------- Cards ----
  List<CardModel> getCardsForDeck(String deckId) {
    final cards = _cards.values.where((c) => c.deckId == deckId).toList();
    cards.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return cards;
  }

  Future<void> saveCard(CardModel card) => _cards.put(card.id, card);

  Future<void> saveCards(List<CardModel> cards) async {
    await _cards.putAll({for (final c in cards) c.id: c});
  }

  Future<void> deleteCard(String cardId) => _cards.delete(cardId);

  Future<void> setCardKnown(String cardId, bool isKnown) async {
    final card = _cards.get(cardId);
    if (card != null) {
      card.isKnown = isKnown;
      await card.save();
    }
  }

  /// Reset the `isKnown` flag for every card in a deck (used on study restart).
  Future<void> resetDeckProgress(String deckId) async {
    for (final card in _cards.values.where((c) => c.deckId == deckId)) {
      if (card.isKnown) {
        card.isKnown = false;
        await card.save();
      }
    }
  }

  int cardCount(String deckId) =>
      _cards.values.where((c) => c.deckId == deckId).length;

  int masteredCount(String deckId) =>
      _cards.values.where((c) => c.deckId == deckId && c.isKnown).length;

  // ------------------------------------------------------------- Sessions ----
  Future<void> saveSession(StudySessionModel session) =>
      _sessions.put(session.id, session);

  List<StudySessionModel> getAllSessions() => _sessions.values.toList();

  List<StudySessionModel> getSessionsForDeck(String deckId) =>
      _sessions.values.where((s) => s.deckId == deckId).toList();
}
