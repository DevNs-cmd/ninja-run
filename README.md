# 🥷 Ninja Run: Cyber Drift
> A premium neon-infused cyberpunk endless racer built with Flutter & Flame Engine. Run the neon streets, dodge obstacles, and dominate the leaderboard.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Flame](https://img.shields.io/badge/Flame-1.18-orange)
![Firebase](https://img.shields.io/badge/Firebase-ready-FFCA28?logo=firebase)
![License](https://img.shields.io/badge/License-MIT-green)

---

## 🎮 Features

| Feature | Status |
|---|---|
| Endless racing gameplay | ✅ |
| Neon cyberpunk UI & animations | ✅ |
| Swipe controls for lane movement | ✅ |
| Nitro boost system | ✅ |
| Coins & reward collection | ✅ |
| 5 unlockable cars with stats | ✅ |
| Daily rewards with 7-day streak | ✅ |
| Global leaderboard | ✅ Firebase-ready |
| Pause / resume | ✅ |
| Settings (audio, name, notifications) | ✅ |
| Offline support (Hive local storage) | ✅ |
| Particle effects & glow | ✅ |
| Sound effects & music hooks | ✅ |
| Rewarded ads / IAP (hooks) | ✅ |

---

## 📁 Project Structure

```
lib/
├── main.dart                          # Entry point
├── core/
│   ├── constants/app_constants.dart   # All game tuning values
│   ├── theme/app_theme.dart           # Cyberpunk color palette + typography
│   └── utils/
│       ├── audio_service.dart         # Music + SFX singleton
│       └── app_routes.dart            # Route definitions + transitions
├── data/
│   ├── models/
│   │   ├── car_model.dart             # CarModel + CarRepository
│   │   └── hive/                      # Hive-persisted models
│   │       ├── game_save_model.dart
│   │       └── settings_model.dart
│   └── repositories/
│       ├── leaderboard_repository.dart  # Firebase + mock leaderboard
│       └── cloud_save_repository.dart   # Firebase cloud save
├── game/
│   ├── world/cyber_drift_game.dart    # Core Flame game loop
│   └── components/
│       ├── player_car.dart            # Player with lane movement + hitbox
│       ├── obstacle.dart              # Enemy cars
│       ├── coin.dart                  # Spinning coins
│       ├── power_up.dart              # Nitro/Shield/Magnet pickups
│       └── road.dart                  # Scrolling neon road
├── presentation/
│   ├── providers/game_providers.dart  # Riverpod state providers
│   ├── screens/
│   │   ├── home/
│   │   │   ├── splash_screen.dart
│   │   │   └── main_menu_screen.dart
│   │   ├── game/game_screen.dart      # Game + overlays
│   │   ├── garage/garage_screen.dart  # Car unlock + selection
│   │   ├── leaderboard/leaderboard_screen.dart
│   │   ├── settings/settings_screen.dart
│   │   └── rewards/daily_reward_screen.dart
│   └── widgets/
│       ├── common/
│       │   ├── neon_button.dart       # Reusable neon CTA button
│       │   └── cyber_card.dart        # CyberCard, GlowText, CyberDivider
│       ├── game/game_widgets.dart     # NeonProgressBar, HexStatBadge, etc.
│       └── hud/game_hud.dart          # In-game HUD overlay
assets/
├── fonts/        # Orbitron + Rajdhani font files
├── audio/        # Music + SFX files (.mp3, .wav)
├── images/       # Car sprites, icons
└── animations/   # Lottie JSON files
```

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK `>=3.4.0`
- Dart `>=3.4.0`
- Android Studio or VS Code
- Java 17+

### 1. Clone & Install

```bash
git clone https://github.com/DevNs-cmd/ninja-run.git
cd ninja-run
flutter pub get
```

### 2. Add Fonts

Download from Google Fonts and place in `assets/fonts/`:
- **Orbitron** — Regular, Bold, Black weights
- **Rajdhani** — Regular, SemiBold, Bold weights

### 3. Run (Debug)

```bash
flutter run
```

### 4. Build APK

```bash
flutter build apk --release --split-per-abi
```

APK location: `build/app/outputs/flutter-apk/`

---

## 🔥 Firebase Setup

> The game runs fully offline without Firebase. Firebase only powers the **global leaderboard** and **cloud save**.

### Steps:

1. Create a project at [Firebase Console](https://console.firebase.google.com/)
2. Add Android app with package `com.cyberdrft.cyber_drift_racer`
3. Download `google-services.json` → place in `android/app/`
4. In `lib/main.dart`, uncomment:
   ```dart
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   ```
5. In `lib/data/repositories/leaderboard_repository.dart`, uncomment `FirebaseLeaderboardRepository`
6. Run:
   ```bash
   flutterfire configure
   flutter pub get
   ```

---

## 📱 AdMob Setup

1. Create an AdMob account at [admob.google.com](https://admob.google.com)
2. Create an Android app and get your **App ID**
3. Replace in `AndroidManifest.xml`:
   ```xml
   android:value="ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX"
   ```
4. Replace in `AppConstants`:
   ```dart
   static const String rewardedAdUnit = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
   ```

---

## 🎵 Adding Audio

Place audio files in `assets/audio/`:

| File | Usage |
|---|---|
| `menu_music.mp3` | Main menu BGM (looping) |
| `game_music.mp3` | Gameplay BGM (looping) |
| `coin.wav` | Coin collection SFX |
| `nitro.wav` | Nitro activation SFX |
| `crash.wav` | Collision SFX |
| `click.wav` | Button tap SFX |
| `reward.wav` | Daily reward claim SFX |

Then in `lib/core/utils/audio_service.dart`, uncomment the `AudioPlayer.play()` calls.

---

## 🎨 Customization

### Tune Game Difficulty
Edit `lib/core/constants/app_constants.dart`:
```dart
static const double initialSpeed = 200.0;      // Starting speed
static const double maxSpeed = 900.0;           // Top speed cap
static const double nitroBoostMultiplier = 2.2; // Nitro speed multiplier
static const double obstacleSpawnInterval = 2.5; // Seconds between obstacles
```

### Add New Cars
In `lib/data/models/car_model.dart`:
```dart
const CarModel(
  id: 'my_new_car',
  name: 'MY CAR',
  description: 'Fast and furious.',
  price: 20000,
  speed: 0.85,
  handling: 0.75,
  nitroCapacity: 0.8,
  primaryColor: Colors.orange,
  accentColor: Colors.red,
),
```

---

## 🛠️ Architecture

| Layer | Technology |
|---|---|
| UI Framework | Flutter |
| Game Engine | Flame 1.18 |
| State Management | Riverpod (StateNotifier) |
| Local Storage | Hive |
| Backend | Firebase (Auth, Firestore, Storage) |
| Audio | audioplayers |
| Monetization | google_mobile_ads + in_app_purchase |

---

## 📄 License

MIT License © 2025 Cyber Drift Studio
