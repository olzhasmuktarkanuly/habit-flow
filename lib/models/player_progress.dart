import 'package:equatable/equatable.dart';
import 'achievement.dart';
import 'habit.dart';
import '../utils/streak_calculator.dart';

/// Особенность приложения: опыт (XP), уровни и награды.
///
/// Как начисляется XP:
///  • привычка выполнена — +10 XP;
///  • тренировка выполнена — +15 XP;
///  • каждые 7 дней подряд в лучшей серии привычки — бонус +50 XP.
///
/// Уровни: 1 → 0 XP, 2 → 100, 3 → 300, 4 → 600, 5 → 1000 …
/// (до уровня N нужно 50·N·(N−1) XP — каждый следующий уровень дороже).
class PlayerProgress extends Equatable {
  final int xp;
  final int totalDone;
  final int workoutsDone;
  final int bestStreak;

  const PlayerProgress({
    required this.xp,
    required this.totalDone,
    required this.workoutsDone,
    required this.bestStreak,
  });

  static const int xpPerHabit = 10;
  static const int xpPerWorkout = 15;
  static const int xpPerWeekStreak = 50;

  /// Считает прогресс из привычек и отметок. Чистая функция — легко тестировать.
  factory PlayerProgress.calculate(
    List<Habit> habits,
    Map<String, Set<String>> completions,
  ) {
    var xp = 0;
    var total = 0;
    var workouts = 0;
    var bestStreak = 0;

    for (final habit in habits) {
      final days = completions[habit.id] ?? const <String>{};
      total += days.length;
      if (habit.isWorkout) workouts += days.length;
      xp += days.length * (habit.isWorkout ? xpPerWorkout : xpPerHabit);

      final best = StreakCalculator.best(days);
      xp += (best ~/ 7) * xpPerWeekStreak;
      if (best > bestStreak) bestStreak = best;
    }

    return PlayerProgress(
      xp: xp,
      totalDone: total,
      workoutsDone: workouts,
      bestStreak: bestStreak,
    );
  }

  /// Сколько XP нужно для уровня N.
  static int xpForLevel(int level) => 50 * level * (level - 1);

  int get level {
    var level = 1;
    while (xp >= xpForLevel(level + 1)) {
      level++;
    }
    return level;
  }

  int get xpIntoLevel => xp - xpForLevel(level);

  int get xpNeededForNext => xpForLevel(level + 1) - xpForLevel(level);

  /// Прогресс внутри уровня: 0.0 … 1.0
  double get levelProgress => xpIntoLevel / xpNeededForNext;

  bool isUnlocked(Achievement a) {
    switch (a.goal) {
      case AchievementGoal.totalDone:
        return totalDone >= a.target;
      case AchievementGoal.workoutsDone:
        return workoutsDone >= a.target;
      case AchievementGoal.streak:
        return bestStreak >= a.target;
      case AchievementGoal.level:
        return level >= a.target;
    }
  }

  List<Achievement> get unlocked =>
      Achievement.all.where(isUnlocked).toList();


  /// Equatable: два прогресса равны, если равны числа.
  /// Благодаря этому context.select не перерисовывает экран без изменений.
  @override
  List<Object?> get props => [xp, totalDone, workoutsDone, bestStreak];
}
