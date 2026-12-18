import 'package:flutter/material.dart';

/// По какому показателю открывается награда.
enum AchievementGoal { totalDone, workoutsDone, streak, level }

/// Награда (достижение): открывается, когда показатель дошёл до [target].
class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final AchievementGoal goal;
  final int target;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.goal,
    required this.target,
  });

  static const List<Achievement> all = [
    Achievement(
      id: 'first_step',
      title: 'Первый шаг',
      description: 'Отметьте любую привычку',
      icon: Icons.flag_rounded,
      goal: AchievementGoal.totalDone,
      target: 1,
    ),
    Achievement(
      id: 'streak7',
      title: 'Неделя без пропусков',
      description: 'Серия 7 дней подряд',
      icon: Icons.local_fire_department_rounded,
      goal: AchievementGoal.streak,
      target: 7,
    ),
    Achievement(
      id: 'workout10',
      title: 'Спортсмен',
      description: '10 выполненных тренировок',
      icon: Icons.fitness_center_rounded,
      goal: AchievementGoal.workoutsDone,
      target: 10,
    ),
    Achievement(
      id: 'streak21',
      title: 'Привычка сформирована',
      description: 'Серия 21 день подряд',
      icon: Icons.whatshot_rounded,
      goal: AchievementGoal.streak,
      target: 21,
    ),
    Achievement(
      id: 'done100',
      title: 'Сотня',
      description: '100 отметок всего',
      icon: Icons.military_tech_rounded,
      goal: AchievementGoal.totalDone,
      target: 100,
    ),
    Achievement(
      id: 'level5',
      title: 'Мастер привычек',
      description: 'Достигните 5 уровня',
      icon: Icons.emoji_events_rounded,
      goal: AchievementGoal.level,
      target: 5,
    ),
  ];
}
