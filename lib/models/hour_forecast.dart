import 'package:equatable/equatable.dart';

/// Прогноз на один час (из Open-Meteo REST API).
class HourForecast extends Equatable {
  final DateTime time;
  final double temperature; // °C
  final int precipitationChance; // %
  final double windSpeed; // км/ч

  const HourForecast({
    required this.time,
    required this.temperature,
    required this.precipitationChance,
    required this.windSpeed,
  });

  /// Типобезопасный парсинг: API может прислать 5 (int) или 5.3 (double),
  /// поэтому сначала `as num`, потом toDouble(). Для каждого поля есть запасное значение.
  factory HourForecast.fromJson(Map<String, dynamic> json) {
    return HourForecast(
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime(2000),
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      precipitationChance: (json['precipitation'] as num?)?.toInt() ?? 0,
      windSpeed: (json['wind'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'temperature': temperature,
        'precipitation': precipitationChance,
        'wind': windSpeed,
      };

  /// Подходит ли погода для тренировки на улице.
  bool get isGoodForTraining =>
      temperature >= -5 &&
      temperature <= 30 &&
      precipitationChance <= 40 &&
      windSpeed <= 30;

  /// «Штраф» часа: чем меньше, тем комфортнее (идеал ≈ 18 °C, без осадков и ветра).
  double get score =>
      (temperature - 18).abs() + precipitationChance * 0.3 + windSpeed * 0.2;

  @override
  List<Object?> get props => [time, temperature, precipitationChance, windSpeed];
}
