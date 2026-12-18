import 'package:equatable/equatable.dart';
import '../../models/habit.dart';

/// События — это то, ЧТО произошло. Экран только отправляет событие:
/// context.read<HabitsBloc>().add(ToggleHabitEvent(...)).
abstract class HabitsEvent extends Equatable {
  const HabitsEvent();

  @override
  List<Object?> get props => [];
}

class AddHabitEvent extends HabitsEvent {
  final Habit habit;

  const AddHabitEvent(this.habit);

  @override
  List<Object?> get props => [habit];
}

/// Отметить / снять отметку привычки за день.
class ToggleHabitEvent extends HabitsEvent {
  final String habitId;
  final DateTime day;

  const ToggleHabitEvent(this.habitId, this.day);

  @override
  List<Object?> get props => [habitId, day];
}

class DeleteHabitEvent extends HabitsEvent {
  final String habitId;

  const DeleteHabitEvent(this.habitId);

  @override
  List<Object?> get props => [habitId];
}

class LoadDemoDataEvent extends HabitsEvent {
  const LoadDemoDataEvent();
}

class ClearAllEvent extends HabitsEvent {
  const ClearAllEvent();
}
