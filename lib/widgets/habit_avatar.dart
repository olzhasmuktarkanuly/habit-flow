import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../models/habit_icons.dart';

/// Круглая иконка привычки. Обёрнута в Hero: при переходе в карточку
/// привычки иконка «перелетает» с одного экрана на другой.
class HabitAvatar extends StatelessWidget {
  final Habit habit;
  final double size;

  /// false — без Hero. Нужно, когда та же привычка видна на другой вкладке
  /// (два Hero с одинаковым tag на одном экране вызывают ошибку).
  final bool hero;

  const HabitAvatar({
    super.key,
    required this.habit,
    this.size = 46,
    this.hero = true,
  });

  static String heroTag(String habitId) => 'habit_avatar_$habitId';

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.colorValue);
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(HabitIcons.iconFor(habit.iconKey),
          color: color, size: size * 0.52),
    );
    return hero ? Hero(tag: heroTag(habit.id), child: avatar) : avatar;
  }
}
