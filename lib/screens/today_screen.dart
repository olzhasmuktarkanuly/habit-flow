import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/habits/habits_event.dart';
import '../utils/date_utils.dart';
import '../utils/streak_calculator.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import 'add_habit_screen.dart';
import 'habit_detail_screen.dart';

/// Вкладка «Сегодня»: прогресс дня, поиск и список привычек.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Debounce: фильтруем не на каждую букву, а через 300 мс после последнего ввода.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = value.trim().toLowerCase());
    });
  }

  void _openAdd() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const AddHabitScreen()));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitsBloc>().state;
    final today = DateTime.now();
    final done = state.doneCountOn(today);
    final total = state.habits.length;
    final visible = _query.isEmpty
        ? state.habits
        : state.habits.where((h) => h.name.toLowerCase().contains(_query)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Сегодня, ${DateUtilsX.monthDay(today)}'),
      ),
      floatingActionButton: total == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Привычка'),
            ),
      body: total == 0
          ? EmptyState(
              icon: Icons.checklist_rounded,
              title: 'Пока нет привычек',
              message: 'Создайте первую привычку или загрузите пример за 3 недели.',
              actions: [
                FilledButton.icon(
                  onPressed: _openAdd,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Создать'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.read<HabitsBloc>().add(const LoadDemoDataEvent()),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Загрузить пример'),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          done == total
                              ? 'Всё выполнено! 🎉'
                              : 'Выполнено $done из $total',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: total == 0 ? 0 : done / total,
                            minHeight: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Поиск привычки',
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Ничего не найдено', textAlign: TextAlign.center),
                  ),
                for (final habit in visible) ...[
                  HabitTile(
                    habit: habit,
                    isDone: state.isDone(habit.id, today),
                    streak: StreakCalculator.current(state.doneDaysOf(habit.id), today),
                    // read в обработчике: только отправляем событие в BLoC.
                    onToggle: () => context
                        .read<HabitsBloc>()
                        .add(ToggleHabitEvent(habit.id, today)),
                    onOpen: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => HabitDetailScreen(habitId: habit.id)),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }
}
