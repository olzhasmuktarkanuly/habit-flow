import 'package:flutter/material.dart';
import '../models/achievement.dart';

/// Награда: открыта (золотая иконка) или закрыта (замок).
class AchievementTile extends StatelessWidget {
  final Achievement achievement;
  final bool unlocked;

  const AchievementTile({
    super.key,
    required this.achievement,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor:
                  unlocked ? Colors.amber.withValues(alpha: 0.2) : scheme.surfaceContainerHighest,
              child: Icon(
                unlocked ? achievement.icon : Icons.lock_outline_rounded,
                color: unlocked ? Colors.amber.shade700 : scheme.outline,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(achievement.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(achievement.description, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
            if (unlocked)
              Icon(Icons.check_circle_rounded, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}
