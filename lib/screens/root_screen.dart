import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/habits/habits_state.dart';
import '../services/deep_link_service.dart';
import 'habit_detail_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';
import 'stats_screen.dart';
import 'today_screen.dart';
import 'training_screen.dart';

/// Главный экран с нижней навигацией (5 вкладок).
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  final DeepLinkService _deepLinks = DeepLinkService();
  StreamSubscription<Uri>? _linkSubscription;

  static const List<Widget> _tabs = [
    TodayScreen(),
    StatsScreen(),
    TrainingScreen(),
    RewardsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initDeepLinks() async {
    final initial = await _deepLinks.getInitialLink();
    if (initial != null) _openLink(initial);
    try {
      _linkSubscription = _deepLinks.linkStream.listen(_openLink, onError: (_) {});
    } catch (_) {
      // На некоторых платформах поток ссылок недоступен.
    }
  }

  /// habitflow://habit/{id} -> карточка привычки.
  void _openLink(Uri uri) {
    final id = DeepLinkService.habitIdFromUri(uri);
    if (id == null || !mounted) return;
    final habit = context.read<HabitsBloc>().state.habitById(id);
    if (habit == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Привычка не найдена')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: habit.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch в build: отметили привычку на любом экране -> бейдж обновился сразу.
    final habitsState = context.watch<HabitsBloc>().state;
    final remaining = habitsState.remainingOn(DateTime.now());
    final rewards = habitsState.progress.unlocked.length;

    return BlocListener<HabitsBloc, HabitsState>(
      // Сообщение «Новая награда!», когда число открытых наград выросло.
      listenWhen: (prev, curr) =>
          curr.progress.unlocked.length > prev.progress.unlocked.length,
      listener: (context, state) {
        final newest = state.progress.unlocked.last;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text('🏆 Новая награда: ${newest.title}'),
            action: SnackBarAction(
              label: 'Открыть',
              onPressed: () => setState(() => _index = 3),
            ),
          ));
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: _tabs),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: Badge(
                isLabelVisible: remaining > 0,
                label: Text('$remaining'),
                child: const Icon(Icons.today_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: remaining > 0,
                label: Text('$remaining'),
                child: const Icon(Icons.today_rounded),
              ),
              label: 'Сегодня',
            ),
            const NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Статистика',
            ),
            const NavigationDestination(
              icon: Icon(Icons.wb_sunny_outlined),
              selectedIcon: Icon(Icons.wb_sunny_rounded),
              label: 'Тренировка',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: rewards > 0,
                label: Text('$rewards'),
                child: const Icon(Icons.emoji_events_outlined),
              ),
              selectedIcon: const Icon(Icons.emoji_events_rounded),
              label: 'Награды',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Профиль',
            ),
          ],
        ),
      ),
    );
  }
}
