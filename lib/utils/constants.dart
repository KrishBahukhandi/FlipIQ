import 'package:intl/intl.dart';

/// App-wide constant values: categories, limits, radii and storage keys.
class AppConstants {
  AppConstants._();

  // Deck categories shown in the create/edit screen.
  static const List<String> categories = [
    'General',
    'Math',
    'Science',
    'Language',
    'History',
    'Law',
    'Medical',
    'Custom',
  ];

  // Border radius
  static const double cardRadius = 16;
  static const double buttonRadius = 12;
  static const double chipRadius = 20;

  // Field limits
  static const int maxDeckTitleLength = 60;
  static const int maxCardFrontLength = 200;
  static const int maxCardBackLength = 300;

  // Quiz
  static const int maxQuizQuestions = 20;
  static const Duration quizFeedbackDelay = Duration(milliseconds: 800);

  // Timer
  static const List<int> timerOptions = [10, 15, 20, 30];
  static const int defaultTimerDuration = 15;

  // Ads
  static const int interstitialEverySessions = 2;

  // Hive box names
  static const String decksBox = 'decks';
  static const String cardsBox = 'cards';
  static const String sessionsBox = 'sessions';

  // SharedPreferences keys
  static const String keyIsDarkMode = 'isDarkMode';
  static const String keyThemeColorIndex = 'themeColorIndex';
  static const String keyQuizTimerEnabled = 'quizTimerEnabled';
  static const String keyTimerDuration = 'timerDuration';
  static const String keyShuffleDefault = 'shuffleDefault';
  static const String keyReminderEnabled = 'reminderEnabled';
  static const String keyReminderTime = 'reminderTime';
  static const String keyDarkModeUnlocked = 'darkModeUnlocked';
  static const String keyCurrentStreak = 'currentStreak';
  static const String keyLastStreakDate = 'lastStreakDate';
  static const String keyInterstitialCounter = 'interstitialCounter';

  // Session modes
  static const String modeStudy = 'study';
  static const String modeQuiz = 'quiz';

  // External links
  static const String privacyPolicyUrl =
      'https://flipiq.app/privacy';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.flipiq.flipiq';
}

/// Human-friendly "last studied" label, e.g. "Studied 2 days ago".
String formatLastStudied(DateTime? date) {
  if (date == null) return 'Never studied';
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'Studied just now';
  if (diff.inMinutes < 60) return 'Studied ${diff.inMinutes}m ago';
  if (diff.inHours < 24) return 'Studied ${diff.inHours}h ago';
  final days = diff.inDays;
  if (days == 1) return 'Studied yesterday';
  if (days < 7) return 'Studied $days days ago';
  if (days < 30) return 'Studied ${(days / 7).floor()}w ago';
  return 'Studied on ${DateFormat('MMM d').format(date)}';
}

/// Longer date label, e.g. "Jun 7, 2026".
String formatDateLong(DateTime? date) {
  if (date == null) return 'Never';
  return DateFormat('MMM d, y').format(date);
}
