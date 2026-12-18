import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import '../models/hour_forecast.dart';

/// Локальное хранилище (SharedPreferences + JSON).
class StorageService {
  final SharedPreferences _prefs;

  const StorageService(this._prefs);

  static const String _keyDark = 'hf_dark_mode';
  static const String _keyCity = 'hf_city';
  static const String _keyHabits = 'hf_habits_json';
  static const String _keyCompletions = 'hf_completions_json';
  static const String _keyForecastPrefix = 'hf_forecast_';

  bool get isDarkMode => _prefs.getBool(_keyDark) ?? false;
  Future<bool> setDarkMode(bool value) => _prefs.setBool(_keyDark, value);

  String? get city => _prefs.getString(_keyCity);
  Future<bool> setCity(String value) => _prefs.setString(_keyCity, value);

  List<Habit> loadHabits() {
    final raw = _prefs.getString(_keyHabits);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => Habit.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveHabits(List<Habit> habits) => _prefs.setString(
      _keyHabits, jsonEncode(habits.map((h) => h.toJson()).toList()));

  /// Отметки: { habitId: ['2026-12-01', '2026-12-02', ...] }
  Map<String, Set<String>> loadCompletions() {
    final raw = _prefs.getString(_keyCompletions);
    if (raw == null || raw.isEmpty) return {};
    try {
      return completionsFromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return {};
    }
  }

  Future<bool> saveCompletions(Map<String, Set<String>> completions) =>
      _prefs.setString(_keyCompletions, jsonEncode(completionsToJson(completions)));

  /// Set нельзя положить в JSON напрямую — превращаем в List.
  static Map<String, dynamic> completionsToJson(Map<String, Set<String>> c) =>
      c.map((id, days) => MapEntry(id, days.toList()..sort()));

  static Map<String, Set<String>> completionsFromJson(Map<String, dynamic> json) =>
      json.map((id, days) => MapEntry(
          id, (days as List<dynamic>).map((d) => d.toString()).toSet()));

  /// Офлайн-кеш прогноза для каждого города.
  CachedForecast? loadForecast(String city) {
    final raw = _prefs.getString('$_keyForecastPrefix$city');
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return CachedForecast(
        savedAt: DateTime.parse(json['savedAt'] as String),
        hours: (json['hours'] as List<dynamic>)
            .map((e) => HourForecast.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveForecast(String city, List<HourForecast> hours) =>
      _prefs.setString(
        '$_keyForecastPrefix$city',
        jsonEncode({
          'savedAt': DateTime.now().toIso8601String(),
          'hours': hours.map((h) => h.toJson()).toList(),
        }),
      );

  Future<void> clearHabits() async {
    await _prefs.remove(_keyHabits);
    await _prefs.remove(_keyCompletions);
  }
}

/// Прогноз, сохранённый на диск, и время сохранения.
class CachedForecast {
  final DateTime savedAt;
  final List<HourForecast> hours;

  const CachedForecast({required this.savedAt, required this.hours});
}
