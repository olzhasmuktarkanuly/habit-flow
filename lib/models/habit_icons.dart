import 'package:flutter/material.dart';

/// Иконки и цвета для привычек. В JSON храним ключ строки, а не сам IconData.
class HabitIcons {
  const HabitIcons._();

  static const Map<String, IconData> icons = {
    'water': Icons.water_drop_rounded,
    'run': Icons.directions_run_rounded,
    'book': Icons.menu_book_rounded,
    'gym': Icons.fitness_center_rounded,
    'sleep': Icons.bedtime_rounded,
    'yoga': Icons.self_improvement_rounded,
    'code': Icons.code_rounded,
    'walk': Icons.directions_walk_rounded,
  };

  static const List<int> colors = [
    0xFF00897B,
    0xFF1E88E5,
    0xFF8E24AA,
    0xFFF4511E,
    0xFF43A047,
    0xFFFFB300,
  ];

  static IconData iconFor(String key) => icons[key] ?? Icons.star_rounded;
}
