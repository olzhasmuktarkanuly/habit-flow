import 'package:equatable/equatable.dart';
import '../../models/habit.dart';
import '../../models/player_progress.dart';
import '../../utils/date_utils.dart';

/// Неизменяемое состояние: список привычек и отметки по дням.
class HabitsState extends Equatable {
  final List<Habit> habits;

  /// { habitId: {'2026-12-01', '2026-12-02', ...} }
  final Map<String, Set<String>> completions;

  const HabitsState({
    this.habits = const [],
    this.completions = const {},
  });

  HabitsState copyWith({
    List<Habit>? habits,
    Map<String, Set<String>>? completions,
  }) {
    return HabitsState(
      habits: habits ?? this.habits,
      completions: completions ?? this.completions,
    );
  }

  Set<String> doneDaysOf(String habitId) =>
      completions[habitId] ?? const <String>{};

  bool isDone(String habitId, DateTime day) =>
      doneDaysOf(habitId).contains(DateUtilsX.dayKey(day));

  int doneCountOn(DateTime day) {
    final key = DateUtilsX.dayKey(day);
    return habits.where((h) => doneDaysOf(h.id).contains(key)).length;
  }

  /// Доля выполненных привычек за день (для тепловой карты): 0.0 … 1.0
  double ratioOn(DateTime day) =>
      habits.isEmpty ? 0 : doneCountOn(day) / habits.length;

  /// Сколько привычек осталось сегодня — число на бейдже вкладки «Сегодня».
  int remainingOn(DateTime day) => habits.length - doneCountOn(day);

  /// Особенность приложения: XP, уровень, награды.
  PlayerProgress get progress => PlayerProgress.calculate(habits, completions);

  Habit? habitById(String id) {
    for (final h in habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  @override
  List<Object?> get props => [habits, completions];
}
