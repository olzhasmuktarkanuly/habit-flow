import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/habits/habits_state.dart';
import '../utils/date_utils.dart';
import '../utils/streak_calculator.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_avatar.dart';
import '../widgets/heatmap_grid.dart';
import '../widgets/stat_card.dart';

/// Статистика: итоги, карусель (неделя / 12 недель) и серии по привычкам.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HabitsBloc>().state;
    final progress = state.progress;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Статистика')),
      body: state.habits.isEmpty
          ? const EmptyState(
              icon: Icons.insights_rounded,
              title: 'Нет данных',
              message: 'Добавьте привычки на вкладке «Сегодня».',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                          icon: Icons.check_circle_rounded,
                          value: '${progress.totalDone}',
                          label: 'всего отметок'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                          icon: Icons.local_fire_department_rounded,
                          value: '${progress.bestStreak}',
                          label: 'лучшая серия',
                          color: Colors.orange),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                          icon: Icons.bolt_rounded,
                          value: '${progress.xp}',
                          label: 'XP · ур. ${progress.level}',
                          color: Colors.amber.shade700),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _page == 0 ? 'Последние 7 дней' : 'Последние 12 недель',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const Icon(Icons.swipe_rounded, size: 18),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Карусель PageView: свайп между двумя графиками.
                        SizedBox(
                          height: 250,
                          child: PageView(
                            controller: _pageController,
                            onPageChanged: (i) => setState(() => _page = i),
                            children: [
                              _WeekBars(state: state),
                              Column(
                                children: [
                                  HeatmapGrid(
                                    color: scheme.primary,
                                    valueFor: state.ratioOn,
                                  ),
                                  const SizedBox(height: 6),
                                  HeatmapLegend(color: scheme.primary),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < 2; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.all(3),
                                width: _page == i ? 20 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _page == i
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Серии по привычкам',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final habit in state.habits)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: HabitAvatar(habit: habit, size: 40, hero: false),
                    title: Text(habit.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                        'лучшая: ${StreakCalculator.best(state.doneDaysOf(habit.id))} дн.'),
                    trailing: Text(
                      '🔥 ${StreakCalculator.current(state.doneDaysOf(habit.id), DateTime.now())}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Столбики выполнения за последние 7 дней.
class _WeekBars extends StatelessWidget {
  final HabitsState state;

  const _WeekBars({required this.state});

  @override
  Widget build(BuildContext context) {
    final today = DateUtilsX.dateOnly(DateTime.now());
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 6; i >= 0; i--)
          Expanded(
            child: Builder(builder: (context) {
              final day = DateUtilsX.addDays(today, -i);
              final ratio = state.ratioOn(day);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${state.doneCountOn(day)}',
                        style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Flexible(
                      child: FractionallySizedBox(
                        heightFactor: ratio == 0 ? 0.03 : ratio,
                        child: Container(
                          decoration: BoxDecoration(
                            color: i == 0 ? scheme.primary : scheme.primary.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(DateUtilsX.weekdayName(day),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w400)),
                  ],
                ),
              );
            }),
          ),
      ],
    );
  }
}
