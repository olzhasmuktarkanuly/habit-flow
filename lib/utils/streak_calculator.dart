import 'date_utils.dart';

/// Подсчёт серий (streak) — сколько дней подряд выполнялась привычка.
class StreakCalculator {
  const StreakCalculator._();

  /// Текущая серия.
  /// Правило «льготного дня»: если сегодня ещё не отмечено, серия не сгорает —
  /// считаем от вчера. Иначе утром у всех серии были бы 0.
  static int current(Set<String> doneDays, DateTime today) {
    var day = DateUtilsX.dateOnly(today);
    if (!doneDays.contains(DateUtilsX.dayKey(day))) {
      day = DateUtilsX.addDays(day, -1);
    }
    var streak = 0;
    while (doneDays.contains(DateUtilsX.dayKey(day))) {
      streak++;
      day = DateUtilsX.addDays(day, -1);
    }
    return streak;
  }

  /// Лучшая серия за всё время.
  static int best(Set<String> doneDays) {
    if (doneDays.isEmpty) return 0;
    final days = doneDays.map(DateUtilsX.parseDayKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final expected = DateUtilsX.addDays(days[i - 1], 1);
      run = DateUtilsX.isSameDay(days[i], expected) ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }
}
