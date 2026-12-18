import 'package:flutter/material.dart';
import '../models/habit.dart';
import 'habit_avatar.dart';

/// Строка привычки на экране «Сегодня».
class HabitTile extends StatelessWidget {
  final Habit habit;
  final bool isDone;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const HabitTile({
    super.key,
    required this.habit,
    required this.isDone,
    required this.streak,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.colorValue);
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onOpen,
        contentPadding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        leading: HabitAvatar(habit: habit),
        title: Text(
          habit.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(Icons.local_fire_department_rounded,
                size: 16, color: streak > 0 ? Colors.orange : null),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '$streak дн. подряд · ${habit.isWorkout ? 'тренировка' : 'привычка'}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: isDone ? 'Снять отметку' : 'Выполнено',
          iconSize: 32,
          onPressed: onToggle,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              key: ValueKey(isDone),
              color: isDone ? color : null,
            ),
          ),
        ),
      ),
    );
  }
}
