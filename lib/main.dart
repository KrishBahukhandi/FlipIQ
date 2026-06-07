import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/card_provider.dart';
import 'providers/deck_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/stats_provider.dart';
import 'services/ad_service.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Local database + notifications.
  await DatabaseService.instance.init();
  await NotificationService.instance.init();

  // AdMob — initialize before runApp; don't let an ad failure block startup.
  try {
    await AdService.instance.init();
  } catch (e) {
    debugPrint('AdMob init failed: $e');
  }

  // Load persisted settings + streak before first frame.
  final settings = SettingsProvider();
  await settings.load();
  final stats = StatsProvider();
  await stats.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: stats),
        ChangeNotifierProvider(create: (_) => DeckProvider()..loadDecks()),
        ChangeNotifierProvider(create: (_) => CardProvider()),
      ],
      child: const FlipIQApp(),
    ),
  );
}
