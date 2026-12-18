import '../models/habit.dart';
import '../utils/date_utils.dart';

/// Демо-данные для показа: 3 привычки и история за 3 недели.
/// История детерминированная (без Random), поэтому каждый раз одинаковая.
class DemoData {
  const DemoData._();

  static List<Habit> habits(DateTime now) => [
        Habit(
          id: 'demo_water',
          name: 'Выпить 2 л воды',
          kind: HabitKind.habit,
          iconKey: 'water',
          colorValue: 0xFF1E88E5,
          createdAt: DateUtilsX.addDays(now, -21),
        ),
        Habit(
          id: 'demo_run',
          name: 'Пробежка 3 км',
          kind: HabitKind.workout,
          iconKey: 'run',
          colorValue: 0xFFF4511E,
          createdAt: DateUtilsX.addDays(now, -21),
        ),
        Habit(
          id: 'demo_read',
          name: 'Читать 20 минут',
          kind: HabitKind.habit,
          iconKey: 'book',
          colorValue: 0xFF8E24AA,
          createdAt: DateUtilsX.addDays(now, -21),
        ),
      ];

  static Map<String, Set<String>> completions(DateTime now) {
    final water = <String>{};
    final run = <String>{};
    final read = <String>{};
    // i = 1..21 — прошлые дни (сегодня пользователь отметит сам).
    for (var i = 1; i <= 21; i++) {
      final key = DateUtilsX.dayKey(DateUtilsX.addDays(now, -i));
      water.add(key); // каждый день -> серия 21
      if (i % 2 == 0) run.add(key); // через день
      if (i % 4 != 0) read.add(key); // 3 из 4 дней
    }
    return {'demo_water': water, 'demo_run': run, 'demo_read': read};
  }
}
