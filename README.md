# FlipIQ — Flip. Learn. Conquer.

A clean, modern flashcard & quiz app built with Flutter. Create decks, study
with animated flip cards, and test yourself with auto-generated multiple-choice
quizzes. Free and ad-supported (Google AdMob).

## Features

- **Decks & cards** — create/edit decks with categories, color tags, and cards
  (Hive local storage, cascade delete).
- **Study mode** — fullscreen 3D flip cards, "Got It" / "Don't Know" swipe flow,
  shuffle, restart.
- **Quiz mode** — auto-generated MCQs (1 correct + up to 3 distractors), instant
  green/red feedback, optional per-question timer.
- **Results** — animated score ring, accuracy stats, wrong-answer review (quiz).
- **Stats** — study streak, weekly activity bar chart (fl_chart), per-deck
  mastery, "needs more practice" list.
- **Settings** — dark mode (unlocked via rewarded ad), theme color, quiz timer,
  shuffle default, daily study reminder (local notification).
- **AdMob** — banner (Home + Results), interstitial (after every 2 sessions),
  rewarded (dark-mode unlock).

## Tech stack

Flutter · Hive · Provider · google_mobile_ads · flip_card · fl_chart ·
flutter_local_notifications · shared_preferences · google_fonts (Nunito) · uuid.

## Getting started

```bash
flutter pub get
# Regenerate Hive adapters if you change a model:
dart run build_runner build --delete-conflicting-outputs
flutter run            # debug on a connected device/emulator
flutter build apk      # release build (see checklist below)
```

> **Hive codegen note:** `hive_generator` ships an older analyzer that cannot
> parse the newest Dart syntax (e.g. dot-shorthands like `.fromSeed`). Keep
> `lib/main.dart` and the model files free of such syntax when running
> `build_runner`, or codegen will fail with "Expected an identifier".

## Before a Play Store release

- [ ] Replace the **test** AdMob IDs with real ones:
  - App ID in `android/app/src/main/AndroidManifest.xml`
  - Unit IDs in `lib/services/ad_service.dart`
- [ ] Update `applicationId` / signing config in `android/app/build.gradle.kts`.
- [ ] App icon (512×512), feature graphic (1024×500), screenshots.
- [ ] `flutter build appbundle`.

## Notes / deviations from the original spec

These choices were made to keep the documented features working on the current
Flutter SDK; behavior matches the spec unless noted:

1. **State management:** Provider (the spec allowed "Provider or Riverpod").
2. **AdMob IDs:** Google's official **test** IDs are used during development
   (spec used `XXXX` placeholders and said to use test IDs in dev).
3. **Fonts:** Nunito is loaded at runtime via `google_fonts` instead of bundling
   `.ttf` files.
4. **Empty-state illustration:** a Material icon is used instead of an SVG
   (no `flutter_svg` in the dependency list).
5. **Privacy Policy / Rate:** opened in the external browser via `url_launcher`
   (added dependency) rather than an in-app WebView.
6. **`timezone`** is declared directly (required by notification scheduling).
7. **Navigation shell:** `lib/screens/main_screen.dart` hosts the 3 bottom-nav
   tabs (Home/Stats/Settings); full-screen flows are pushed routes.
8. **Theme color** applies app-wide via `ColorScheme.primary`.
9. **Study score:** Results shows cards answered correctly on the first try
   (i.e. never marked "Don't Know"), since a study session only ends once every
   card has been "Got It".
10. **Android:** `minSdk 21` and core-library desugaring are enabled (required by
    `flutter_local_notifications`).
