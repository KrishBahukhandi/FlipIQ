import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/deck_model.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

/// Aggregated stats for one deck (used in the per-deck breakdown).
class DeckStat {
  final DeckModel deck;
  final int total;
  final int mastered;
  final double accuracy; // 0..1

  DeckStat({
    required this.deck,
    required this.total,
    required this.mastered,
    required this.accuracy,
  });
}

/// Computes progress stats from sessions/decks/cards and tracks the streak.
class StatsProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  int _currentStreak = 0;
  int get currentStreak => _currentStreak;

  Future<void> load() async {
    await _refreshStreak();
    notifyListeners();
  }

  /// Total cards studied across all sessions, all time.
  int get totalCardsStudied =>
      _db.getAllSessions().fold(0, (sum, s) => sum + s.totalCards);

  /// Overall accuracy across all sessions (0..1).
  double get overallAccuracy {
    final sessions = _db.getAllSessions();
    final total = sessions.fold(0, (sum, s) => sum + s.totalCards);
    if (total == 0) return 0;
    final known = sessions.fold(0, (sum, s) => sum + s.knownCards);
    return known / total;
  }

  /// Cards studied per day for the last 7 days (index 6 == today).
  List<int> get weeklyActivity {
    final result = List<int>.filled(7, 0);
    final today = _dateOnly(DateTime.now());
    for (final s in _db.getAllSessions()) {
      final diff = today.difference(_dateOnly(s.completedAt)).inDays;
      if (diff >= 0 && diff < 7) {
        result[6 - diff] += s.totalCards;
      }
    }
    return result;
  }

  /// Weekday labels aligned with [weeklyActivity] (e.g. Mon, Tue …).
  List<String> get weekdayLabels {
    final today = DateTime.now();
    return [
      for (int i = 6; i >= 0; i--)
        DateFormat('E').format(today.subtract(Duration(days: i)))
    ];
  }

  List<DeckStat> deckStats() {
    final stats = _db.getAllDecks().map((d) {
      final total = _db.cardCount(d.id);
      final mastered = _db.masteredCount(d.id);
      return DeckStat(
        deck: d,
        total: total,
        mastered: mastered,
        accuracy: total == 0 ? 0 : mastered / total,
      );
    }).toList();
    stats.sort((a, b) {
      final aDate = a.deck.lastStudied ?? a.deck.createdAt;
      final bDate = b.deck.lastStudied ?? b.deck.createdAt;
      return bDate.compareTo(aDate);
    });
    return stats;
  }

  List<DeckStat> get decksNeedingPractice =>
      deckStats().where((s) => s.total > 0 && s.accuracy < 0.7).toList();

  /// Records that the user completed a session today, updating the streak.
  Future<void> registerStudyToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateOnly(DateTime.now());
    final lastStr = prefs.getString(AppConstants.keyLastStreakDate);
    int streak = prefs.getInt(AppConstants.keyCurrentStreak) ?? 0;

    if (lastStr == null) {
      streak = 1;
    } else {
      final diff = today.difference(_dateOnly(DateTime.parse(lastStr))).inDays;
      if (diff == 0) {
        if (streak == 0) streak = 1; // first session ever today
      } else if (diff == 1) {
        streak += 1;
      } else {
        streak = 1;
      }
    }

    await prefs.setInt(AppConstants.keyCurrentStreak, streak);
    await prefs.setString(
        AppConstants.keyLastStreakDate, today.toIso8601String());
    _currentStreak = streak;
    notifyListeners();
  }

  Future<void> _refreshStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastStr = prefs.getString(AppConstants.keyLastStreakDate);
    final stored = prefs.getInt(AppConstants.keyCurrentStreak) ?? 0;
    if (lastStr == null) {
      _currentStreak = 0;
      return;
    }
    final diff =
        _dateOnly(DateTime.now()).difference(_dateOnly(DateTime.parse(lastStr)))
            .inDays;
    // Streak stays alive only if the last study was today or yesterday.
    _currentStreak = diff <= 1 ? stored : 0;
  }

  /// Recompute everything (call when returning to the Stats tab).
  void refresh() => notifyListeners();

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
