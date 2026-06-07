import 'package:flutter/material.dart';

/// Lightweight navigation helpers + route name constants.
///
/// FlipIQ passes rich objects (decks, cards, results) between screens, so most
/// navigation uses [MaterialPageRoute] directly through these helpers rather
/// than string-based named routes.
class AppRoutes {
  AppRoutes._();

  // Route names (kept for reference / analytics).
  static const String splash = '/';
  static const String home = '/home';
  static const String createDeck = '/create-deck';
  static const String deckDetail = '/deck-detail';
  static const String studyMode = '/study';
  static const String quizMode = '/quiz';
  static const String results = '/results';

  /// Push [page] onto the stack.
  static Future<T?> push<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: (_) => page),
    );
  }

  /// Replace the current route with [page].
  static Future<T?> replace<T>(BuildContext context, Widget page) {
    return Navigator.of(context).pushReplacement(
      MaterialPageRoute<T>(builder: (_) => page),
    );
  }

  /// Pop until the first route (back to the home shell).
  static void popToRoot(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
