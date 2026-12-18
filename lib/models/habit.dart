import 'package:equatable/equatable.dart';

/// Тип: обычная привычка или тренировка.
enum HabitKind { habit, workout }

/// Привычка пользователя. Отметки о выполнении хранятся отдельно (в HabitsState).
class Habit extends Equatable {
  final String id;
  final String name;
  final HabitKind kind;
  final String iconKey;
  final int colorValue;
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorValue,
    required this.createdAt,
  });

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: (json['id'] ?? '').toString(),
      name: json['name'] as String? ?? 'Без названия',
      kind: json['kind'] == 'workout' ? HabitKind.workout : HabitKind.habit,
      iconKey: json['icon'] as String? ?? 'water',
      colorValue: (json['color'] as num?)?.toInt() ?? 0xFF00897B,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2000),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind.name,
        'icon': iconKey,
        'color': colorValue,
        'createdAt': createdAt.toIso8601String(),
      };

  bool get isWorkout => kind == HabitKind.workout;

  @override
  List<Object?> get props => [id, name, kind, iconKey, colorValue, createdAt];
}
