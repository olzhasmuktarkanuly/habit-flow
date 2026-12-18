import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/habits/habits_event.dart';
import '../services/deep_link_service.dart';
import '../utils/date_utils.dart';
import '../utils/streak_calculator.dart';
import '../widgets/habit_avatar.dart';
import '../widgets/heatmap_grid.dart';
import '../widgets/stat_card.dart';

/// Карточка привычки: серии, тепловая карта, отметка прошлых дней.
class HabitDetailScreen extends StatelessWidget {
  final String habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить привычку?'),
        content: Text('«$name» и вся её история будут удалены.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<HabitsBloc>().add(DeleteHabitEvent(habitId));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitsBloc>().state;
    final habit = state.habitById(habitId);
    if (habit == null) {
      return const Scaffold(body: Center(child: Text('Привычка удалена')));
    }

    final days = state.doneDaysOf(habit.id);
    final today = DateTime.now();
    final color = Color(habit.colorValue);
    final doneToday = state.isDone(habit.id, today);

    return Scaffold(
      appBar: AppBar(
        title: Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Скопировать ссылку',
            icon: const Icon(Icons.link_rounded),
            onPressed: () {
              Clipboard.setData(
                  ClipboardData(text: DeepLinkService.linkForHabit(habit.id)));
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ссылка скопирована')));
            },
          ),
          IconButton(
            tooltip: 'Удалить',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, habit.name),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: HabitAvatar(habit: habit, size: 96)),
          const SizedBox(height: 12),
          Text(
            habit.isWorkout ? 'Тренировка' : 'Привычка',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_rounded,
                  value: '${StreakCalculator.current(days, today)}',
                  label: 'текущая серия',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.emoji_events_rounded,
                  value: '${StreakCalculator.best(days)}',
                  label: 'лучшая серия',
                  color: Colors.amber.shade700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.check_circle_rounded,
                  value: '${days.length}',
                  label: 'всего раз',
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: doneToday ? null : color,
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () =>
                context.read<HabitsBloc>().add(ToggleHabitEvent(habit.id, today)),
            icon: Icon(doneToday ? Icons.undo_rounded : Icons.check_rounded),
            label: Text(doneToday ? 'Снять отметку за сегодня' : 'Выполнено сегодня'),
          ),
          const SizedBox(height: 24),
          const Text('Последние 12 недель',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Нажмите на день, чтобы отметить его задним числом',
              style: TextStyle(fontSize: 12.5)),
          const SizedBox(height: 12),
          HeatmapGrid(
            color: color,
            valueFor: (day) => days.contains(DateUtilsX.dayKey(day)) ? 1 : 0,
            onDayTap: (day) =>
                context.read<HabitsBloc>().add(ToggleHabitEvent(habit.id, day)),
          ),
          const SizedBox(height: 8),
          HeatmapLegend(color: color),
        ],
      ),
    );
  }
}
