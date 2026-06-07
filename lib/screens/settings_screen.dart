import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/settings_provider.dart';
import '../services/ad_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _sectionHeader(context, 'Appearance'),
          _darkModeTile(context, settings),
          _themeColorTile(context, settings),
          _sectionHeader(context, 'Study'),
          SwitchListTile(
            title: const Text('Quiz Timer'),
            subtitle: const Text('Add a countdown to each quiz question'),
            value: settings.quizTimerEnabled,
            activeThumbColor: settings.primaryColor,
            onChanged: settings.setQuizTimerEnabled,
          ),
          _timerDurationTile(context, settings),
          SwitchListTile(
            title: const Text('Shuffle Cards by Default'),
            subtitle: const Text('Randomize card order in study mode'),
            value: settings.shuffleDefault,
            activeThumbColor: settings.primaryColor,
            onChanged: settings.setShuffleDefault,
          ),
          _sectionHeader(context, 'Notifications'),
          SwitchListTile(
            title: const Text('Daily Study Reminder'),
            subtitle: const Text('Get a nudge to keep your streak alive'),
            value: settings.reminderEnabled,
            activeThumbColor: settings.primaryColor,
            onChanged: settings.setReminderEnabled,
          ),
          if (settings.reminderEnabled)
            ListTile(
              title: const Text('Reminder Time'),
              trailing: Text(
                settings.reminderTime.format(context),
                style: AppTextStyles.body(color: settings.primaryColor)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: settings.reminderTime,
                );
                if (picked != null) {
                  await settings.setReminderTime(picked);
                }
              },
            ),
          _sectionHeader(context, 'About'),
          const ListTile(
            title: Text('App Version'),
            trailing: Text('1.0.0'),
          ),
          ListTile(
            title: const Text('Rate this App'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _launch(context, AppConstants.playStoreUrl),
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _launch(context, AppConstants.privacyPolicyUrl),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(text,
          style: AppTextStyles.caption(
                  color: context.read<SettingsProvider>().primaryColor)
              .copyWith(fontWeight: FontWeight.w800, letterSpacing: 1)),
    );
  }

  Widget _darkModeTile(BuildContext context, SettingsProvider settings) {
    if (settings.darkModeUnlocked) {
      return SwitchListTile(
        secondary: const Icon(Icons.dark_mode_outlined),
        title: const Text('Dark Mode'),
        value: settings.isDarkMode,
        activeThumbColor: settings.primaryColor,
        onChanged: settings.setDarkMode,
      );
    }
    return ListTile(
      leading: const Icon(Icons.lock_outline),
      title: const Text('Dark Mode'),
      subtitle: const Text('Watch a short ad to unlock dark mode'),
      trailing: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: settings.primaryColor),
        icon: const Icon(Icons.play_circle_outline, size: 18),
        label: const Text('Watch ad'),
        onPressed: () => _watchAdForDarkMode(context, settings),
      ),
    );
  }

  Future<void> _watchAdForDarkMode(
      BuildContext context, SettingsProvider settings) async {
    final messenger = ScaffoldMessenger.of(context);
    final earned = await AdService.instance.showRewarded();
    if (earned) {
      await settings.unlockDarkMode();
      messenger.showSnackBar(
        const SnackBar(content: Text('Dark mode unlocked! 🎉')),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ad not ready yet — please try again.')),
      );
    }
  }

  Widget _themeColorTile(BuildContext context, SettingsProvider settings) {
    return ListTile(
      title: const Text('Theme Color'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(AppColors.themeColors.length, (i) {
          final color = AppColors.themeColors[i];
          final selected = settings.themeColorIndex == i;
          return GestureDetector(
            onTap: () => settings.setThemeColorIndex(i),
            child: Container(
              margin: const EdgeInsets.only(left: 10),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(color: Colors.white, width: 2)
                    : null,
                boxShadow: selected
                    ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6)]
                    : null,
              ),
              child: selected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          );
        }),
      ),
    );
  }

  Widget _timerDurationTile(BuildContext context, SettingsProvider settings) {
    final options = AppConstants.timerOptions;
    final currentIndex = options.indexOf(settings.timerDuration).clamp(0, 3);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Text('Timer Duration'),
          Expanded(
            child: Slider(
              value: currentIndex.toDouble(),
              min: 0,
              max: (options.length - 1).toDouble(),
              divisions: options.length - 1,
              label: '${settings.timerDuration}s',
              activeColor: settings.primaryColor,
              onChanged: settings.quizTimerEnabled
                  ? (v) => settings.setTimerDuration(options[v.round()])
                  : null,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text('${settings.timerDuration}s',
                textAlign: TextAlign.end,
                style: AppTextStyles.body(
                    color: Theme.of(context).textTheme.bodyLarge?.color)),
          ),
        ],
      ),
    );
  }

  Future<void> _launch(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.parse(url);
    final ok = await canLaunchUrl(uri) &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not open $url')),
      );
    }
  }
}
