import 'package:flutter/material.dart';
import '../models/hour_forecast.dart';
import '../utils/date_utils.dart';

/// Одна строка прогноза: час, температура, осадки, ветер.
class ForecastTile extends StatelessWidget {
  final HourForecast hour;
  final bool isBest;

  const ForecastTile({super.key, required this.hour, this.isBest = false});

  @override
  Widget build(BuildContext context) {
    final good = hour.isGoodForTraining;
    return ListTile(
      dense: true,
      leading: Icon(
        isBest
            ? Icons.star_rounded
            : good
                ? Icons.check_circle_outline
                : Icons.do_not_disturb_on_outlined,
        color: isBest ? Colors.amber : (good ? Colors.green : Colors.redAccent),
      ),
      title: Text(
        '${DateUtilsX.weekdayName(hour.time)} ${DateUtilsX.formatHour(hour.time)} · '
        '${hour.temperature.toStringAsFixed(0)}°C',
        style: TextStyle(fontWeight: isBest ? FontWeight.w700 : FontWeight.w500),
      ),
      subtitle: Text(
        'Осадки ${hour.precipitationChance}% · ветер ${hour.windSpeed.toStringAsFixed(0)} км/ч',
      ),
    );
  }
}
