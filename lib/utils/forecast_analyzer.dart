import '../models/hour_forecast.dart';

/// Подбор лучшего часа для тренировки на улице.
class ForecastAnalyzer {
  const ForecastAnalyzer._();

  /// Только будущие часы.
  static List<HourForecast> upcoming(List<HourForecast> hours, DateTime now) =>
      hours.where((h) => !h.time.isBefore(DateTime(now.year, now.month, now.day, now.hour))).toList();

  /// Лучший час с 6:00 до 22:00: погода подходит и «штраф» (score) минимальный.
  /// null — подходящего часа нет.
  static HourForecast? bestHour(List<HourForecast> hours) {
    HourForecast? best;
    for (final h in hours) {
      if (h.time.hour < 6 || h.time.hour > 22) continue;
      if (!h.isGoodForTraining) continue;
      if (best == null || h.score < best.score) best = h;
    }
    return best;
  }
}
