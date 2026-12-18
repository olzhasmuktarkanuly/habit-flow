import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'package:http/http.dart' as http;
import '../models/city.dart';
import '../models/hour_forecast.dart';

/// Понятная ошибка сети для экрана.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// REST API прогноза погоды Open-Meteo (бесплатно, без ключа).
class WeatherApiService {
  final http.Client _client;

  WeatherApiService({http.Client? client}) : _client = client ?? http.Client();

  static const Duration _timeout = Duration(seconds: 10);

  Uri _uri(City city) => Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '${city.latitude}',
        'longitude': '${city.longitude}',
        'hourly': 'temperature_2m,precipitation_probability,wind_speed_10m',
        'forecast_days': '2',
        'timezone': 'auto',
      });

  /// Прогноз на ближайшие 24 часа.
  Future<List<HourForecast>> fetchHourly(City city) async {
    try {
      final response = await _client.get(_uri(city)).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(response.statusCode >= 500
            ? 'Сервер погоды недоступен (${response.statusCode}). Попробуйте позже.'
            : 'Ошибка запроса (${response.statusCode}).');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return parseHourly(json, DateTime.now());
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException('Нет подключения к интернету.');
    } on TimeoutException {
      throw const ApiException('Сервер не ответил за 10 секунд.');
    } on http.ClientException {
      throw const ApiException('Нет подключения к интернету.');
    } on FormatException {
      throw const ApiException('Сервер прислал неверные данные.');
    } catch (_) {
      throw const ApiException('Что-то пошло не так. Попробуйте ещё раз.');
    }
  }

  /// Open-Meteo присылает параллельные массивы:
  /// hourly.time[i], hourly.temperature_2m[i] … — собираем из них объекты по часам.
  static List<HourForecast> parseHourly(Map<String, dynamic> json, DateTime now) {
    final hourly = json['hourly'] as Map<String, dynamic>? ?? const {};
    final times = hourly['time'] as List<dynamic>? ?? const [];
    final temps = hourly['temperature_2m'] as List<dynamic>? ?? const [];
    final rain = hourly['precipitation_probability'] as List<dynamic>? ?? const [];
    final wind = hourly['wind_speed_10m'] as List<dynamic>? ?? const [];

    dynamic at(List<dynamic> list, int i) => i < list.length ? list[i] : null;

    final currentHour = DateTime(now.year, now.month, now.day, now.hour);
    final hours = <HourForecast>[];
    for (var i = 0; i < times.length; i++) {
      final forecast = HourForecast.fromJson({
        'time': times[i],
        'temperature': at(temps, i),
        'precipitation': at(rain, i),
        'wind': at(wind, i),
      });
      if (!forecast.time.isBefore(currentHour)) hours.add(forecast);
      if (hours.length == 24) break;
    }
    return hours;
  }
}
