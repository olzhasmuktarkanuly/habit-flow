import 'package:habit_flow/blocs/habits/habits_state.dart';
import 'package:habit_flow/models/achievement.dart';
import 'package:habit_flow/models/habit.dart';
import 'package:habit_flow/models/hour_forecast.dart';
import 'package:habit_flow/models/player_progress.dart';
import 'package:habit_flow/services/deep_link_service.dart';
import 'package:habit_flow/services/demo_data.dart';
import 'package:habit_flow/services/weather_api_service.dart';
import 'package:habit_flow/utils/date_utils.dart';
import 'package:habit_flow/utils/streak_calculator.dart';
import 'package:habit_flow/widgets/level_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 16);
  String day(int daysAgo) => DateUtilsX.dayKey(DateUtilsX.addDays(today, -daysAgo));

  group('StreakCalculator', () {
    test('сегодня не отмечено — серия считается от вчера', () {
      expect(StreakCalculator.current({day(1), day(2), day(3)}, today), 3);
    });

    test('пропуск обрывает серию', () {
      expect(StreakCalculator.current({day(0), day(1), day(3)}, today), 2);
    });

    test('лучшая серия через границу месяца', () {
      final days = {'2026-11-29', '2026-11-30', '2026-12-01', '2026-12-05'};
      expect(StreakCalculator.best(days), 3);
    });
  });

  group('PlayerProgress (XP и уровни)', () {
    test('пороги уровней', () {
      expect(PlayerProgress.xpForLevel(1), 0);
      expect(PlayerProgress.xpForLevel(2), 100);
      expect(PlayerProgress.xpForLevel(5), 1000);
    });

    test('демо-данные: 670 XP, уровень 4, награды за серии 7 и 21 день', () {
      final progress = PlayerProgress.calculate(
        DemoData.habits(today),
        DemoData.completions(today),
      );
      // вода 21×10 + бонус 3×50, бег 10×15, чтение 16×10
      expect(progress.xp, 670);
      expect(progress.level, 4);
      expect(progress.bestStreak, 21);
      expect(
        progress.unlocked.map((a) => a.id),
        containsAll(['streak7', 'streak21']),
      );
      expect(progress.isUnlocked(Achievement.all.last), isFalse); // 5 уровня ещё нет
    });
  });

  test('HabitsState: бейдж «осталось сегодня»', () {
    final habits = DemoData.habits(today);
    final state = HabitsState(
      habits: habits,
      completions: {
        habits.first.id: {DateUtilsX.dayKey(today)},
      },
    );
    expect(state.remainingOn(today), 2);
    expect(state.ratioOn(today), closeTo(1 / 3, 0.001));
  });

  test('HourForecast.fromJson: int превращается в double, null — в значение по умолчанию', () {
    final h = HourForecast.fromJson(
        {'time': '2026-12-16T10:00', 'temperature': 5, 'precipitation': null, 'wind': 12});
    expect(h.temperature, 5.0);
    expect(h.temperature, isA<double>());
    expect(h.precipitationChance, 0);
  });

  test('parseHourly собирает часы из параллельных массивов', () {
    final hours = WeatherApiService.parseHourly({
      'hourly': {
        'time': ['2026-12-16T09:00', '2026-12-16T10:00', '2026-12-16T11:00'],
        'temperature_2m': [1, 2.5, 4],
        'precipitation_probability': [0, 10, 20],
        'wind_speed_10m': [5, 6, 7],
      }
    }, DateTime(2026, 12, 16, 10, 30));
    expect(hours.length, 2); // 09:00 уже прошёл
    expect(hours.first.temperature, 2.5);
  });

  test('deep link habitflow://habit/{id}', () {
    expect(DeepLinkService.habitIdFromUri(Uri.parse('habitflow://habit/demo_run')),
        'demo_run');
    expect(DeepLinkService.habitIdFromUri(Uri.parse('narxoz://store/product/1')),
        isNull);
  });

  test('Habit переживает JSON', () {
    final habit = DemoData.habits(today)[1];
    final copy = Habit.fromJson(habit.toJson());
    expect(copy, habit);
    expect(copy.isWorkout, isTrue);
  });

  testWidgets('LevelCard показывает уровень и XP', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: LevelCard(
          progress: PlayerProgress(xp: 150, totalDone: 15, workoutsDone: 0, bestStreak: 3),
        ),
      ),
    ));
    expect(find.text('Уровень 2 · 150 XP'), findsOneWidget);
    expect(find.text('50 / 200 XP до уровня 3'), findsOneWidget);
  });
}
