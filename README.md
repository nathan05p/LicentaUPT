# ⚔️ Medieval Life OS

A personal development & productivity app wrapped in medieval pixel-art aesthetics.
Built with Flutter — runs natively on iOS & Android.

---

## 🏗️ Project Structure

```
lib/
├── main.dart                    # Entry point + app gate logic
├── theme/
│   └── medieval_theme.dart      # Colors, fonts, decorations
├── models/
│   ├── character.dart           # Hero model, XP, levels, titles
│   ├── quest.dart               # Task/Quest model
│   └── habit.dart               # Habit model with streak logic
├── providers/
│   └── app_provider.dart        # State management (Provider)
├── screens/
│   ├── character_creation_screen.dart
│   ├── main_hall_screen.dart    # Dashboard / hub
│   ├── quests_screen.dart       # Tasks management
│   └── habits_screen.dart       # Habits + streaks
└── widgets/
    └── medieval_widgets.dart    # Reusable UI components
```

---

## 🚀 Setup

### Prerequisites
- Flutter SDK >= 3.0.0
- Dart >= 3.0.0
- Android Studio or Xcode (for device emulation)

### Install & Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on connected device or emulator
flutter run

# 3. Build release APK (Android)
flutter build apk --release

# 4. Build release IPA (iOS)
flutter build ios --release
```

---

## 📦 Dependencies

| Package              | Purpose                          |
|----------------------|----------------------------------|
| `provider`           | State management                 |
| `shared_preferences` | Local persistence                |
| `hive`               | Fast local DB (future use)       |
| `flutter_animate`    | Animations & micro-interactions  |
| `google_fonts`       | Cinzel, Crimson Text, Press Start 2P |
| `audioplayers`       | Background music & SFX           |
| `percent_indicator`  | XP progress bars                 |
| `uuid`               | Unique IDs for quests/habits     |

---

## 🎨 Visual Design System

**Palette:**
- Background: `#0D0A07` (near-black parchment)
- Gold accent: `#D4A017` / `#F5C842`
- Parchment text: `#E8D5A3`
- Danger/HP: `#CC3333`
- Nature/Complete: `#4CAF50`
- Magic/Info: `#5B9BD5`

**Fonts:**
- `Cinzel Decorative` — titles & level displays
- `Cinzel` — labels & headers
- `Crimson Text` — body text
- `Press Start 2P` — XP & stats (pixel aesthetic)

---

## 🗺️ V1 Features

- [x] Character Creation (4 classes: Warrior, Mage, Ranger, Cleric)
- [x] Main Hall dashboard with kingdom visual
- [x] Quest Board (Tasks) with difficulty & XP
- [x] Habits with streak tracking & bonus XP
- [x] XP system with level-up notifications
- [x] Kingdom stage progression (Hovel → Village → Town → Castle → Empire)
- [x] Persistent storage (SharedPreferences)

## 🗺️ V2 Roadmap

- [ ] Pixel art sprites for each character class
- [ ] Ambient medieval music & SFX
- [ ] Tavern module (Diet & Nutrition)
- [ ] Kingdom visual map that grows
- [ ] Statistics & progress charts
- [ ] Gemini AI quest suggestions

---

## 🤖 AI Integration (Planned)

```dart
// Gemini API for dynamic quest descriptions
// Add your API key to lib/services/gemini_service.dart
const geminiApiKey = 'YOUR_KEY_HERE';
```

Use Google AI Studio to generate:
- Personalized quest suggestions based on habits
- NPC dialogue for kingdom events  
- Weekly progress "chronicles" in medieval prose

---

## 🎵 Adding Audio Assets

Place audio files in `assets/audio/`:
- `tavern_ambience.mp3` — background loop
- `quest_complete.mp3` — completion sound
- `level_up.mp3` — level up fanfare
- `coin.mp3` — XP gain

All audio is optional and respects the user's sound toggle.
