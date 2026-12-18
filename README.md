# Habit Flow — трекер привычек и тренировок (iOS)

Финальный проект по дисциплине **Mobile Development (RMPFlutter 3301)**, Университет Нархоз.
Приложение на Flutter: привычки и тренировки, серии и тепловая карта, прогноз погоды для
тренировок по REST API (Open-Meteo), **уровни, XP и награды**, офлайн-хранение.

## Скриншоты

| Сегодня | Привычка | Статистика | Тренировка |
|---|---|---|---|
| ![](docs/screenshots/today.png) | ![](docs/screenshots/detail.png) | ![](docs/screenshots/stats.png) | ![](docs/screenshots/training.png) |

| Ошибка + Retry | Награды | Тёмная тема | Профиль |
|---|---|---|---|
| ![](docs/screenshots/error.png) | ![](docs/screenshots/rewards.png) | ![](docs/screenshots/dark.png) | ![](docs/screenshots/profile.png) |

## Особенность: уровни, XP и награды

| Действие | XP |
|---|---|
| Привычка выполнена | +10 |
| Тренировка выполнена | +15 |
| Каждые 7 дней подряд в лучшей серии | +50 |

Уровни: 2 — 100 XP, 3 — 300 XP, 4 — 600 XP, 5 — 1000 XP (формула `50·N·(N−1)`).

| Награда | Условие |
|---|---|
| Первый шаг | 1 отметка |
| Неделя без пропусков | серия 7 дней |
| Спортсмен | 10 тренировок |
| Привычка сформирована | серия 21 день |
| Сотня | 100 отметок |
| Мастер привычек | уровень 5 |

Когда открывается награда, появляется сообщение «Новая награда!» и растёт бейдж вкладки.
Расчёт — чистая функция `PlayerProgress.calculate` (`lib/models/player_progress.dart`), покрыта тестами.

## Экраны

| Экран | Что делает |
|---|---|
| Вход / регистрация | Форма с валидацией, аккаунты и токен в зашифрованном хранилище, вход гостем |
| Сегодня | Прогресс дня, поиск с debounce, отметка привычек, бейдж «осталось» на вкладке |
| Привычка | Hero-анимация иконки, текущая и лучшая серия, тепловая карта 12 недель |
| Новая привычка | Название, тип (привычка/тренировка), иконка, цвет |
| Статистика | Итоги, карусель `PageView` (неделя / 12 недель), серии по привычкам |
| Тренировка (REST) | Open-Meteo: загрузка → прогноз → ошибка с **Retry**, Pull-to-Refresh, офлайн-кеш |
| Награды | Уровень, XP, достижения |
| Профиль | Тёмная тема, пример данных, удаление, выход |

## Архитектура

```
lib/
├── main.dart        # чтение диска и сессии ДО runApp, MultiProvider + MultiBlocProvider
├── models/          # Habit, HourForecast, Achievement, PlayerProgress, City, AppUser
├── providers/       # ThemeProvider (ChangeNotifier)
├── blocs/
│   ├── auth/        # AuthCubit
│   └── habits/      # HabitsBloc + события + состояние
├── services/        # HTTP API, SharedPreferences, secure storage, авторизация, deep links
├── screens/         # экраны
├── widgets/         # тепловая карта, карточки, плитки
├── utils/           # даты, серии, анализ прогноза
└── theme/           # светлая и тёмная тема
```

## Где что в коде (для защиты)

| Требование | Файл |
|---|---|
| `emit` с новым состоянием, глубокая копия Map | `blocs/habits/habits_bloc.dart` → `_onToggle`, `_update` |
| `notifyListeners()` | `providers/theme_provider.dart` |
| `watch` в build / `read` в нажатиях | `screens/root_screen.dart` (бейдж), `screens/today_screen.dart` |
| `(json[...] as num).toDouble()` | `models/hour_forecast.dart` → `HourForecast.fromJson` |
| `try/catch`, `SocketException`, Retry | `services/weather_api_service.dart`, `screens/training_screen.dart` |
| Тема и данные до `runApp()` | `main.dart` |
| Кеш на диск через `jsonEncode` | `services/storage_service.dart` |
| Токен в Keychain / KeyStore | `services/secure_storage_service.dart` |

## Зависимости

| Пакет | Зачем |
|---|---|
| provider | ThemeProvider, внедрение сервисов |
| flutter_bloc, equatable | BLoC и сравнение состояний |
| http | REST API погоды (Open-Meteo) |
| shared_preferences | привычки, отметки, тема, кеш прогноза (JSON) |
| flutter_secure_storage | токен сессии и аккаунты в зашифрованном виде |
| app_links | deep link `habitflow://habit/{id}` |
| flutter_native_splash, flutter_launcher_icons, flutter_lints (dev) | splash, иконка, анализатор |

## Бонусы

- `flutter_secure_storage`: токен и аккаунты в Keychain / KeyStore
- Deep link `habitflow://habit/{id}` открывает карточку привычки
- Поиск с debounce 300 мс на экране «Сегодня»
- Своя иконка и splash

```bash
adb shell am start -a android.intent.action.VIEW -d "habitflow://habit/demo_water"
```

## Запуск

```bash
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
flutter test
flutter build apk --release   # для показа на Android-телефоне
```

Сборка под iPhone — на Mac (Xcode). Демо-вход: `demo@habitflow.kz` / `123456`, или «Продолжить без аккаунта».

## Демо (3 минуты)

1. Вход → Профиль → «Загрузить пример за 3 недели» → «Награды»: уровень 4, открыты 2 награды за серии.
2. «Сегодня»: отметить привычку → бейдж на вкладке уменьшился сразу.
3. Открыть привычку (Hero) → тепловая карта; «Статистика» → листать `PageView`.
4. «Тренировка»: прогноз; включить авиарежим → сменить город → ошибка → выключить → Retry.
5. Профиль → тёмная тема.
6. Полностью закрыть приложение и открыть снова: вход, тема и привычки на месте.
