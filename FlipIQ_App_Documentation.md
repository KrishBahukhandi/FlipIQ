# FlipIQ — Flashcard & Quiz Maker
## Complete Android App Documentation for Claude Code

---

## 1. App Overview

**App Name:** FlipIQ  
**Tagline:** *Flip. Learn. Conquer.*  
**Platform:** Android (Flutter)  
**Monetization:** Google AdMob (Banner, Interstitial, Rewarded)  
**Target Audience:** Students, exam preppers, self-learners aged 13–30  

FlipIQ is a clean, modern flashcard and quiz app that lets users create card decks, study them with animated flip cards, and test themselves with auto-generated multiple-choice quizzes. It earns revenue through AdMob ads placed strategically without disrupting the study experience.

---

## 2. Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| Local Database | Hive (hive + hive_flutter) |
| Ads | google_mobile_ads (AdMob) |
| State Management | Provider or Riverpod |
| Animations | flutter_card_swiper, flip_card package |
| Notifications | flutter_local_notifications |
| Preferences | shared_preferences |
| UUID generation | uuid package |
| Charts (Stats) | fl_chart |

---

## 3. Design System

### Colors
```dart
// Primary palette
primaryColor:     Color(0xFF6C5CE7)   // Deep purple
accentColor:      Color(0xFFFF6B6B)   // Coral red (CTAs)
successColor:     Color(0xFF00B894)   // Green (correct)
errorColor:       Color(0xFFD63031)   // Red (wrong)

// Light mode
bgLight:          Color(0xFFF8F9FA)
surfaceLight:     Color(0xFFFFFFFF)
textPrimary:      Color(0xFF2D3436)
textSecondary:    Color(0xFF636E72)

// Dark mode
bgDark:           Color(0xFF1A1A2E)
surfaceDark:      Color(0xFF242444)
textPrimaryDark:  Color(0xFFEEEEEE)
```

### Typography
- **Font:** Nunito (Google Fonts)
- H1: 28px, Bold
- H2: 22px, SemiBold
- Body: 16px, Regular
- Caption: 12px, Regular
- Button: 15px, Bold

### Deck Color Tags (6 presets)
```dart
deckColors: [
  Color(0xFF6C5CE7),  // Purple
  Color(0xFF00B894),  // Teal
  Color(0xFFFF6B6B),  // Coral
  Color(0xFF0984E3),  // Blue
  Color(0xFFFDAC5D),  // Orange
  Color(0xFFE17055),  // Salmon
]
```

### Border Radius
- Cards: 16px
- Buttons: 12px
- Chips/Badges: 20px

---

## 4. App Navigation Structure

```
Bottom Navigation Bar (3 tabs):
├── 🏠 Home        → HomeScreen
├── 📊 Stats       → StatsScreen
└── ⚙️ Settings    → SettingsScreen

Full Screen Routes (no bottom nav):
├── CreateDeckScreen
├── DeckDetailScreen
├── CardEditorScreen
├── StudyModeScreen
├── QuizModeScreen
└── ResultsScreen
```

---

## 5. Screen-by-Screen Specification

---

### 5.1 Splash Screen
**File:** `splash_screen.dart`

**Layout:**
- Full screen with `primaryColor` (#6C5CE7) background
- Center: App logo (lightning bolt + card icon, white, 80px)
- Below logo: "FlipIQ" in white, 36px Bold
- Below name: "Flip. Learn. Conquer." in white 60% opacity, 14px
- Auto-navigate to HomeScreen after 2 seconds

---

### 5.2 Home Screen
**File:** `home_screen.dart`

**AppBar:**
- Title: "FlipIQ" with logo icon (left)
- No elevation, transparent background
- Right: Avatar/initials circle (no login needed, just decorative)

**Body layout (top to bottom):**

1. **Greeting banner** (subtle card, rounded, primaryColor gradient)
   - "Good morning! 👋" (time-based: morning/afternoon/evening)
   - Subtext: "You have X decks · Y cards total"
   - Study streak badge: "🔥 3 day streak" (or 0 if none)

2. **Search bar**
   - Full width, rounded, light grey fill
   - Placeholder: "Search your decks..."
   - Filters decks in real time

3. **"My Decks" section header**
   - Left: "My Decks" label, 18px SemiBold
   - Right: List/Grid toggle icon button

4. **Deck Grid (default: 2 columns)**
   - Each deck card shows:
     - Color accent bar (left side, 6px wide, deck's color)
     - Deck title (bold, 16px, max 2 lines)
     - Category chip (small pill badge)
     - Card count: "12 cards"
     - Last studied: "Studied 2 days ago" or "Never studied"
     - Two buttons: **Study** (filled) and **Quiz** (outlined)
   - Tap card body → DeckDetailScreen
   - Long press → show Delete/Edit bottom sheet

5. **Empty state** (when no decks):
   - Illustration (simple SVG of a card)
   - "No decks yet"
   - "Tap + to create your first deck"

6. **FAB (Floating Action Button)**
   - Bottom right, primaryColor
   - "+" icon
   - Navigates to CreateDeckScreen

7. **Banner Ad**
   - Fixed at very bottom of screen
   - AdMob banner unit
   - Does NOT overlay content (scaffold has bottomNavigationBar above it? No — place banner inside body as last widget with fixed height 50px)

---

### 5.3 Create / Edit Deck Screen
**File:** `create_deck_screen.dart`

**AppBar:**
- Back arrow (left)
- Title: "New Deck" or "Edit Deck"
- Right: "Save" text button (primaryColor, disabled until title filled)

**Body:**

1. **Deck Title input**
   - Large text field, 20px
   - Placeholder: "Deck title (e.g. Biology Chapter 3)"
   - Character limit: 60
   - Shows character count

2. **Category selector**
   - Label: "Category"
   - Horizontal scrollable chip row:
     - General, Math, Science, Language, History, Law, Medical, Custom
   - Selected chip: filled primaryColor, others outlined

3. **Color picker**
   - Label: "Deck Color"
   - Row of 6 colored circles (40px each)
   - Selected: shows checkmark overlay

4. **Divider + "Cards" section**
   - Header: "Cards (X added)"
   - List of added cards: each row shows front text (truncated) + edit/delete icon
   - "+ Add Card" button (outlined, full width) → opens CardEditorScreen as modal bottom sheet

5. **Note at bottom:** "You can add more cards later from the deck view."

---

### 5.4 Card Editor Screen (Modal Bottom Sheet)
**File:** `card_editor_screen.dart`

Opens as a draggable bottom sheet, height ~70% of screen.

**Layout:**
- Handle bar at top
- Title: "Add Card" or "Edit Card"
- **Front (Question)** label + TextField (multiline, max 4 lines, 200 chars)
- **Back (Answer)** label + TextField (multiline, max 4 lines, 300 chars)
- Character counters for both fields
- Row of two buttons at bottom:
  - "Save & Add Another" (outlined) — saves and clears fields
  - "Save & Done" (filled primaryColor) — saves and closes sheet

**Validation:** Both fields must be non-empty to enable save buttons.

---

### 5.5 Deck Detail Screen
**File:** `deck_detail_screen.dart`

**AppBar:**
- Back arrow
- Title: Deck name
- Right: 3-dot menu → Edit Deck / Delete Deck

**Body:**

1. **Hero section** (colored card matching deck color)
   - Deck title, large bold
   - "X cards · Category"
   - Last studied date

2. **Action buttons row** (2 big buttons)
   - 🎴 **Study** → StudyModeScreen (filled, primaryColor)
   - 🧠 **Quiz** → QuizModeScreen (outlined, primaryColor)
   - Disabled with tooltip "Add at least 2 cards" if deck has < 2 cards

3. **Progress bar**
   - "X of Y cards mastered"
   - Linear progress bar (green fill)

4. **Cards list**
   - Section header: "All Cards" + card count
   - Each card: list tile with front text (bold) + back text (muted) below
   - Trailing: Edit icon
   - Swipe left to delete (with confirmation snackbar + undo)

5. **FAB:** "+" to add new card → CardEditorScreen

---

### 5.6 Study Mode Screen
**File:** `study_mode_screen.dart`

**No AppBar** — fullscreen immersive experience.

**Layout (top to bottom):**

1. **Top bar** (custom)
   - Left: X button to exit (confirms with dialog)
   - Center: Progress indicator "3 / 12"
   - Right: "Restart" icon button

2. **Linear progress bar** (full width, primaryColor fill)

3. **Flip Card** (center of screen, takes ~55% of screen height)
   - Size: ~340px wide, ~220px tall
   - Rounded corners (20px), shadow
   - **Front face:** White card, "QUESTION" label top-left (grey caption), front text centered (large, bold)
   - **Back face:** primaryColor background, "ANSWER" label top-left (white caption), back text centered (white, bold)
   - Tap anywhere on card → 3D horizontal flip animation (400ms)
   - "Tap to flip" hint label below card (disappears after first flip)

4. **Action buttons** (only visible after card has been flipped at least once)
   - Two large buttons, side by side:
     - ❌ **"Don't Know"** — red outlined button, swipes card left
     - ✅ **"Got It"** — green filled button, swipes card right
   - Card swipes with animation to the respective side

5. **Shuffle toggle** (small chip at bottom): "Shuffle: ON/OFF"

**Logic:**
- Deck cards shuffled by default
- "Don't Know" cards go back into the queue (shown again later)
- Session ends when all cards have been answered "Got It"
- On session end → navigate to ResultsScreen

---

### 5.7 Quiz Mode Screen
**File:** `quiz_mode_screen.dart`

**AppBar:**
- Back (exit with confirmation)
- Title: "Quiz Mode"
- Right: "Q 3/10" counter chip

**Body:**

1. **Timer bar** (optional, shown only if timer enabled in settings)
   - Animated countdown bar from full to empty (default 15s per question)
   - Turns red when < 5s left

2. **Question card**
   - Rounded card, white/surface color
   - "Question X of Y" caption
   - Question text, 20px bold, centered, vertically centered in card

3. **Answer options (4 buttons)**
   - Full width, rounded (12px), outlined
   - Each shows: letter badge (A B C D) + answer text
   - On tap:
     - Correct: button fills green, others disabled
     - Wrong: tapped button fills red, correct fills green
     - 0.8s delay then auto-advance to next question

4. **Next button** (only shown after answer selected, bottom right)
   - "Next →" filled primaryColor

**Quiz generation logic:**
- Each question: 1 correct answer (back of a card) + 3 random wrong answers (backs of other cards in deck)
- Questions = all cards in deck (or max 20 if deck > 20 cards)

---

### 5.8 Results Screen
**File:** `results_screen.dart`

**No AppBar** — full screen result view.

**Layout:**

1. **Score emoji header**
   - 100%: 🏆 "Perfect Score!"
   - 80–99%: ⭐ "Excellent!"
   - 60–79%: 👍 "Good Job!"
   - 40–59%: 📚 "Keep Studying!"
   - <40%: 💪 "Don't Give Up!"

2. **Score circle** (large animated circle, 120px)
   - Shows "8/10" in center
   - Ring fills with green progressively on enter

3. **Stats row** (3 boxes)
   - Correct | Wrong | Accuracy %

4. **"Review Wrong Answers" section** (collapsible, only if quiz mode)
   - List of cards you got wrong: shows front + correct answer

5. **Two action buttons**
   - "Try Again" (outlined) → back to StudyMode or QuizMode
   - "Back to Deck" (filled) → DeckDetailScreen

6. **AdMob Banner** at very bottom

**On load:** trigger AdMob interstitial ad (after 1s delay).

---

### 5.9 Stats Screen
**File:** `stats_screen.dart`

**AppBar:** "My Progress"

**Body:**

1. **Top stats row** (3 cards)
   - 🔥 Study Streak (days)
   - 🎴 Total Cards Studied (all time)
   - ✅ Overall Accuracy %

2. **Weekly activity chart**
   - Bar chart (fl_chart) showing cards studied per day, last 7 days
   - X-axis: Mon Tue Wed... | Y-axis: count

3. **Per-deck breakdown list**
   - Each deck: name + accuracy bar + "X mastered / Y total"
   - Sorted by last studied

4. **"Cards Due for Review" section**
   - List of decks where accuracy < 70% — "needs more practice" badge

---

### 5.10 Settings Screen
**File:** `settings_screen.dart`

**AppBar:** "Settings"

**Sections:**

1. **Appearance**
   - Dark Mode toggle (Switch)
   - Theme Color (row of 3 preset swatches: Purple, Blue, Green)

2. **Study**
   - Quiz Timer toggle (enable/disable timer in quiz mode)
   - Timer Duration (slider: 10s / 15s / 20s / 30s)
   - Shuffle Cards by default (toggle)

3. **Notifications**
   - Daily Study Reminder toggle
   - Reminder Time (time picker, shown when toggle is ON)

4. **About**
   - App version
   - Rate this app (opens Play Store)
   - Privacy Policy (opens WebView)

---

## 6. Database Schema (Hive)

### Box: `decks`
```dart
@HiveType(typeId: 0)
class DeckModel extends HiveObject {
  @HiveField(0) String id;           // UUID
  @HiveField(1) String title;
  @HiveField(2) String category;
  @HiveField(3) int colorIndex;      // 0–5 (maps to deckColors list)
  @HiveField(4) DateTime createdAt;
  @HiveField(5) DateTime? lastStudied;
}
```

### Box: `cards`
```dart
@HiveType(typeId: 1)
class CardModel extends HiveObject {
  @HiveField(0) String id;           // UUID
  @HiveField(1) String deckId;       // Foreign key → DeckModel.id
  @HiveField(2) String front;        // Question text
  @HiveField(3) String back;         // Answer text
  @HiveField(4) bool isKnown;        // Mastered flag
  @HiveField(5) DateTime createdAt;
}
```

### Box: `sessions`
```dart
@HiveType(typeId: 2)
class StudySessionModel extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String deckId;
  @HiveField(2) int totalCards;
  @HiveField(3) int knownCards;
  @HiveField(4) String mode;         // "study" or "quiz"
  @HiveField(5) DateTime completedAt;
}
```

### Box: `settings` (key-value via SharedPreferences)
```
isDarkMode: bool
themeColorIndex: int
quizTimerEnabled: bool
timerDuration: int (seconds)
shuffleDefault: bool
reminderEnabled: bool
reminderTime: String ("HH:mm")
```

---

## 7. AdMob Integration

### Ad Unit IDs
Use test IDs during development, replace with real ones before release.

```dart
// lib/services/ad_service.dart
const String bannerAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
const String interstitialAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
const String rewardedAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
```

### Placement Strategy

| Location | Ad Type | Trigger |
|---|---|---|
| HomeScreen bottom | Banner | Always visible |
| ResultsScreen bottom | Banner | Always visible |
| After study/quiz session | Interstitial | On ResultsScreen load (1s delay) |
| Unlock "Dark Mode" | Rewarded | User taps "Watch ad for dark mode" in Settings |

### Ad Rules
- Never show interstitial during an active study or quiz session
- Interstitial frequency cap: max once every 2 completed sessions
- Rewarded dark mode: once unlocked, saved to SharedPreferences (don't ask again)
- Always initialize AdMob in `main()` before `runApp()`

---

## 8. Flutter Project File Structure

```
flipiq/
├── android/
├── lib/
│   ├── main.dart                    # App entry, Hive init, AdMob init
│   ├── app.dart                     # MaterialApp, theme, routes
│   │
│   ├── models/
│   │   ├── deck_model.dart
│   │   ├── deck_model.g.dart        # Hive generated
│   │   ├── card_model.dart
│   │   ├── card_model.g.dart
│   │   ├── session_model.dart
│   │   └── session_model.g.dart
│   │
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── home_screen.dart
│   │   ├── create_deck_screen.dart
│   │   ├── deck_detail_screen.dart
│   │   ├── card_editor_screen.dart
│   │   ├── study_mode_screen.dart
│   │   ├── quiz_mode_screen.dart
│   │   ├── results_screen.dart
│   │   ├── stats_screen.dart
│   │   └── settings_screen.dart
│   │
│   ├── widgets/
│   │   ├── deck_card_widget.dart    # Deck grid/list item
│   │   ├── flip_card_widget.dart    # 3D flip card
│   │   ├── quiz_option_widget.dart  # Answer button (A/B/C/D)
│   │   ├── banner_ad_widget.dart    # Reusable AdMob banner
│   │   ├── score_ring_widget.dart   # Animated score circle
│   │   └── stat_card_widget.dart   # Top stats box
│   │
│   ├── services/
│   │   ├── database_service.dart    # All Hive CRUD operations
│   │   ├── ad_service.dart          # AdMob load/show logic
│   │   └── notification_service.dart
│   │
│   ├── providers/
│   │   ├── deck_provider.dart       # Deck state
│   │   ├── card_provider.dart       # Card state
│   │   ├── stats_provider.dart      # Stats computation
│   │   └── settings_provider.dart   # App settings
│   │
│   └── utils/
│       ├── app_colors.dart          # All color constants
│       ├── app_text_styles.dart     # Typography constants
│       ├── app_routes.dart          # Route names + navigation
│       └── constants.dart           # Category list, deckColors, etc.
│
├── assets/
│   ├── images/
│   │   └── empty_state.svg
│   └── fonts/
│       └── Nunito/
│
├── pubspec.yaml
└── README.md
```

---

## 9. pubspec.yaml Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Database
  hive: ^2.2.3
  hive_flutter: ^1.1.0

  # Ads
  google_mobile_ads: ^4.0.0

  # State management
  provider: ^6.1.1

  # Animations
  flip_card: ^0.7.0

  # Charts
  fl_chart: ^0.68.0

  # Notifications
  flutter_local_notifications: ^17.0.0

  # Utilities
  uuid: ^4.3.3
  shared_preferences: ^2.2.3
  google_fonts: ^6.2.1
  intl: ^0.19.0

dev_dependencies:
  hive_generator: ^2.0.1
  build_runner: ^2.4.9
```

---

## 10. Key Behaviors & Business Logic

### Study Mode Logic
1. Load deck cards, shuffle if setting ON
2. Show cards one by one
3. User taps card → flip animation
4. After flip: show "Got It" / "Don't Know" buttons
5. "Don't Know" → card goes back to end of queue
6. "Got It" → card marked, removed from queue
7. Session ends when queue is empty
8. Save StudySession to Hive, update lastStudied on deck
9. Navigate to ResultsScreen, trigger interstitial ad

### Quiz Mode Logic
1. Take all cards (max 20) from deck
2. For each card: pick 3 random wrong answers from OTHER cards' back text
3. Shuffle the 4 options
4. Show question (front text), user picks answer
5. Immediately show correct/wrong feedback (green/red)
6. Auto-advance after 0.8s
7. At end: tally score, save session, navigate to ResultsScreen

### Streak Logic
- A study streak increments if user completes at least 1 study/quiz session today
- Stored as `lastStreakDate` + `currentStreak` in SharedPreferences
- On app open: check if lastStreakDate = yesterday → keep streak, else reset to 0

### Deck deletion
- Deleting a deck deletes ALL its cards and sessions (cascade delete in DatabaseService)

---

## 11. Android Manifest Requirements

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- AdMob App ID -->
<meta-data
  android:name="com.google.android.gms.ads.APPLICATION_ID"
  android:value="ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX"/>

<!-- Permissions -->
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

---

## 12. Play Store Release Checklist

- [ ] Replace all test AdMob IDs with real ones
- [ ] Set `minSdkVersion 21` in `build.gradle`
- [ ] App icon: 512×512 PNG (no alpha)
- [ ] Feature graphic: 1024×500 PNG
- [ ] Screenshots: at least 2 phone screenshots
- [ ] Short description (80 chars): "Create flashcard decks & ace your quizzes with FlipIQ"
- [ ] Full description: mention subjects, ad-supported free app
- [ ] Content rating: Everyone
- [ ] Build release APK: `flutter build apk --release` or `flutter build appbundle`

---

*Documentation version 1.0 — FlipIQ Android App*
