import 'package:flutter/material.dart';
import '../models/habit_icons.dart';

/// Выбор иконки привычки.
class IconPicker extends StatelessWidget {
  final String selected;
  final int colorValue;
  final ValueChanged<String> onChanged;

  const IconPicker({
    super.key,
    required this.selected,
    required this.colorValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final entry in HabitIcons.icons.entries)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onChanged(entry.key),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: entry.key == selected
                    ? color.withValues(alpha: 0.18)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                border: entry.key == selected
                    ? Border.all(color: color, width: 2)
                    : null,
              ),
              child: Icon(entry.value, color: entry.key == selected ? color : null),
            ),
          ),
      ],
    );
  }
}

/// Выбор цвета привычки.
class ColorPicker extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const ColorPicker({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final value in HabitIcons.colors)
          GestureDetector(
            onTap: () => onChanged(value),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Color(value),
              child: value == selected
                  ? const Icon(Icons.check_rounded, color: Colors.white)
                  : null,
            ),
          ),
      ],
    );
  }
}
