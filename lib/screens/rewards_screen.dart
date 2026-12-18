import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/habits/habits_bloc.dart';
import '../models/achievement.dart';
import '../models/player_progress.dart';
import '../widgets/achievement_tile.dart';
import '../widgets/level_card.dart';

/// Особенность приложения: уровни, XP и награды за серии и тренировки.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // select: экран перерисуется только если изменился прогресс (XP/награды).
    final progress = context.select((HabitsBloc b) => b.state.progress);
    final unlockedCount = progress.unlocked.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Награды')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LevelCard(progress: progress),
          const SizedBox(height: 12),
          const Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Как получить XP:\n'
                '• привычка выполнена — +${PlayerProgress.xpPerHabit} XP\n'
                '• тренировка выполнена — +${PlayerProgress.xpPerWorkout} XP\n'
                '• каждые 7 дней подряд — бонус +${PlayerProgress.xpPerWeekStreak} XP',
                style: TextStyle(height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Открыто $unlockedCount из ${Achievement.all.length}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final a in Achievement.all) ...[
            AchievementTile(
              achievement: a,
              unlocked: progress.isUnlocked(a),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
