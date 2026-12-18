import 'package:flutter/material.dart';
import '../utils/date_utils.dart';

/// Тепловая карта за последние [weeks] недель (как в GitHub).
/// Столбец — неделя, строка — день недели. Чем ярче клетка, тем больше сделано.
/// Размер клетки считается из ширины экрана (LayoutBuilder) — без overflow.
class HeatmapGrid extends StatelessWidget {
  /// Значение дня от 0.0 до 1.0.
  final double Function(DateTime day) valueFor;
  final Color color;
  final int weeks;
  final void Function(DateTime day)? onDayTap;

  const HeatmapGrid({
    super.key,
    required this.valueFor,
    required this.color,
    this.weeks = 12,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateUtilsX.dateOnly(DateTime.now());
    final firstMonday =
        DateUtilsX.addDays(DateUtilsX.mondayOfWeek(today), -7 * (weeks - 1));
    final empty = Theme.of(context).colorScheme.surfaceContainerHighest;

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 3.0;
        const labelWidth = 22.0;
        final cell = ((constraints.maxWidth - labelWidth - gap * weeks) / weeks)
            .clamp(8.0, 28.0);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: labelWidth,
              child: Column(
                children: [
                  for (var d = 0; d < 7; d++)
                    SizedBox(
                      height: cell + gap,
                      child: Text(
                        d.isEven ? DateUtilsX.weekdayName(DateTime(2024, 1, 1 + d)) : '',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                ],
              ),
            ),
            for (var w = 0; w < weeks; w++)
              Padding(
                padding: const EdgeInsets.only(right: gap),
                child: Column(
                  children: [
                    for (var d = 0; d < 7; d++)
                      _cell(
                        DateUtilsX.addDays(firstMonday, w * 7 + d),
                        today,
                        cell,
                        gap,
                        empty,
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _cell(DateTime day, DateTime today, double size, double gap, Color empty) {
    final isFuture = day.isAfter(today);
    final value = isFuture ? 0.0 : valueFor(day);
    final fill = value <= 0
        ? empty
        : Color.lerp(color.withValues(alpha: 0.3), color, value)!;

    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: GestureDetector(
        onTap: isFuture || onDayTap == null ? null : () => onDayTap!(day),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isFuture ? Colors.transparent : fill,
            borderRadius: BorderRadius.circular(3),
            border: DateUtilsX.isSameDay(day, today)
                ? Border.all(color: color, width: 1.5)
                : null,
          ),
        ),
      ),
    );
  }
}

/// Подпись «меньше — больше» под тепловой картой.
class HeatmapLegend extends StatelessWidget {
  final Color color;

  const HeatmapLegend({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    final empty = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const Text('меньше', style: TextStyle(fontSize: 11)),
        const SizedBox(width: 6),
        for (final v in const [0.0, 0.33, 0.66, 1.0])
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              color: v == 0
                  ? empty
                  : Color.lerp(color.withValues(alpha: 0.3), color, v),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 3),
        const Text('больше', style: TextStyle(fontSize: 11)),
      ],
    );
  }
}
