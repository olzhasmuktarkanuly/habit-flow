# Habit Flow — Habit & Workout Tracker (iOS)

Final project for **Mobile Development (RMPFlutter 3301)**, Narxoz University.
A Flutter app for habits and workouts: streaks and a heatmap, a workout weather forecast
from a REST API (Open-Meteo), **levels, XP and achievements**, and offline persistence.

## Screenshots

| Today | Habit | Statistics | Workout |
|---|---|---|---|
| <img src="docs/screenshots/today.png" width="200"> | <img src="docs/screenshots/detail.png" width="200"> | <img src="docs/screenshots/stats.png" width="200"> | <img src="docs/screenshots/training.png" width="200"> |

| Error + Retry | Rewards | Dark Theme | Profile |
|---|---|---|---|
| <img src="docs/screenshots/error.png" width="200"> | <img src="docs/screenshots/rewards.png" width="200"> | <img src="docs/screenshots/dark.png" width="200"> | <img src="docs/screenshots/profile.png" width="200"> |

## Special Feature: Levels, XP and Achievements

| Action | XP |
|---|---|
| Habit completed | +10 |
| Workout completed | +15 |
| Every 7 days in a row in the best streak | +50 |

Levels: 2 — 100 XP, 3 — 300 XP, 4 — 600 XP, 5 — 1000 XP (formula `50·N·(N−1)`).

| Achievement | Condition |
|---|---|
| First Step | 1 check-in |
| A Week Without Gaps | 7-day streak |
| Athlete | 10 workouts |
| Habit Formed | 21-day streak |
| Hundred | 100 check-ins |
| Habit Master | reach level 5 |

When an achievement unlocks, a "New reward!" message appears and the tab badge grows.
The calculation is a pure function `PlayerProgress.calculate` (`lib/models/player_progress.dart`) covered by unit tests.

## Screens

| Screen | What it does |
|---|---|
| Login / Sign up | Validated forms, accounts and token in encrypted storage, guest mode |
| Today | Daily progress, debounced search, habit check-ins, "remaining" badge on the tab |
| Habit | Hero icon animation, current and best streak, 12-week heatmap |
| New Habit | Name, type (habit / workout), icon, color |
| Statistics | Totals, `PageView` carousel (week / 12 weeks), streaks per habit |
| Workout (REST) | Open-Meteo: Loading → Forecast → Error with **Retry**, Pull-to-Refresh, offline cache |
| Rewards | Level, XP, achievements |
| Profile | Dark mode, sample data, reset, log out |

## Architecture

```
lib/
├── main.dart        # loads disk data and session BEFORE runApp, MultiProvider + MultiBlocProvider
├── models/          # Habit, HourForecast, Achievement, PlayerProgress, City, AppUser
├── providers/       # ThemeProvider (ChangeNotifier)
├── blocs/
│   ├── auth/        # AuthCubit
│   └── habits/      # HabitsBloc + events + state
├── services/        # HTTP API, SharedPreferences, secure storage, auth, deep links
├── screens/         # app screens
├── widgets/         # heatmap, cards, tiles
├── utils/           # dates, streaks, forecast analysis
└── theme/           # light and dark themes
```

## Where to Find Things in the Code

| Requirement | File |
|---|---|
| `emit` with a new state, deep copy of the Map | `blocs/habits/habits_bloc.dart` → `_onToggle`, `_update` |
| `notifyListeners()` | `providers/theme_provider.dart` |
| `watch` in build / `read` in callbacks | `screens/root_screen.dart` (badge), `screens/today_screen.dart` |
| `(json[...] as num).toDouble()` | `models/hour_forecast.dart` → `HourForecast.fromJson` |
| `try/catch`, `SocketException`, Retry | `services/weather_api_service.dart`, `screens/training_screen.dart` |
| Theme and data loaded before `runApp()` | `main.dart` |
| Disk cache via `jsonEncode` | `services/storage_service.dart` |
| Token in Keychain / KeyStore | `services/secure_storage_service.dart` |

## Dependencies

| Package | Purpose |
|---|---|
| provider | ThemeProvider, dependency injection |
| flutter_bloc, equatable | BLoC and state comparison |
| http | weather REST API (Open-Meteo) |
| shared_preferences | habits, check-ins, theme, forecast cache (JSON) |
| flutter_secure_storage | encrypted session token and accounts |
| app_links | deep link `habitflow://habit/{id}` |
| flutter_native_splash, flutter_launcher_icons, flutter_lints (dev) | splash screen, app icon, linter |

## Bonus Features

- `flutter_secure_storage`: token and accounts in Keychain / KeyStore
- Deep link `habitflow://habit/{id}` opens the habit card
- Real-time search with 300 ms debounce on the Today screen
- Custom app icon and splash screen

```bash
adb shell am start -a android.intent.action.VIEW -d "habitflow://habit/demo_water"
```

## Getting Started

```bash
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
flutter test
flutter build apk --release   # for demo on an Android phone
```

iOS builds require a Mac with Xcode. Demo account: `student@narxoz.kz` / `123456`, or "Продолжить без аккаунта" (continue as guest).

## Demo (3 minutes)

1. Log in → Profile → "Загрузить пример за 3 недели" (load a 3-week sample) → Rewards: level 4, two streak achievements unlocked.
2. Today: check a habit → the tab badge decreases instantly.
3. Open a habit (Hero) → heatmap; Statistics → swipe the `PageView`.
4. Workout: forecast loads; turn on airplane mode → change the city → error; turn it off → Retry.
5. Profile → dark mode.
6. Fully close the app and reopen it: login, theme and habits are restored.
