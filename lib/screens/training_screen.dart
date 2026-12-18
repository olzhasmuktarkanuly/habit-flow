import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/city.dart';
import '../models/hour_forecast.dart';
import '../services/storage_service.dart';
import '../services/weather_api_service.dart';
import '../utils/date_utils.dart';
import '../utils/forecast_analyzer.dart';
import '../widgets/forecast_tile.dart';

/// 3 состояния экрана по требованиям: загрузка -> успех -> ошибка с Retry.
enum LoadStatus { loading, success, error }

/// Вкладка «Тренировка»: прогноз по REST API и лучшее время для тренировки на улице.
class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  final WeatherApiService _api = WeatherApiService();
  late final StorageService _storage;
  late City _city;

  LoadStatus _status = LoadStatus.loading;
  List<HourForecast> _hours = [];
  String _error = '';
  DateTime? _cachedAt; // не null -> показываем данные из офлайн-кеша

  @override
  void initState() {
    super.initState();
    _storage = context.read<StorageService>();
    _city = City.byName(_storage.city);
    _load();
  }

  /// showLoader: false — при Pull-to-Refresh список остаётся на экране,
  /// а крутится только индикатор RefreshIndicator.
  Future<void> _load({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _status = LoadStatus.loading;
        _error = '';
      });
    }
    try {
      final hours = await _api.fetchHourly(_city);
      await _storage.saveForecast(_city.name, hours);
      if (!mounted) return;
      setState(() {
        _hours = hours;
        _cachedAt = null;
        _status = LoadStatus.success;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      // Pull-to-Refresh при уже показанных данных: оставляем их, сообщаем об ошибке.
      if (!showLoader && _status == LoadStatus.success) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.message)));
        return;
      }
      // Иначе — экран ошибки с кнопкой Retry.
      setState(() {
        _error = e.message;
        _status = LoadStatus.error;
      });
    }
  }

  /// Прогноз из офлайн-кеша (последний успешный ответ, сохранён через jsonEncode).
  List<HourForecast> _cachedUpcoming() {
    final cached = _storage.loadForecast(_city.name);
    if (cached == null) return const [];
    return ForecastAnalyzer.upcoming(cached.hours, DateTime.now());
  }

  void _openCached() {
    final cached = _storage.loadForecast(_city.name);
    final upcoming = _cachedUpcoming();
    if (cached == null || upcoming.isEmpty) return;
    setState(() {
      _hours = upcoming;
      _cachedAt = cached.savedAt;
      _status = LoadStatus.success;
    });
  }

  void _changeCity(City? city) {
    if (city == null || city.name == _city.name) return;
    _city = city;
    _storage.setCity(city.name);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Тренировка на улице'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: DropdownButton<City>(
              value: City.all.firstWhere((c) => c.name == _city.name),
              underline: const SizedBox.shrink(),
              items: [
                for (final c in City.all) DropdownMenuItem(value: c, child: Text(c.name)),
              ],
              onChanged: _changeCity,
            ),
          ),
        ],
      ),
      body: switch (_status) {
        LoadStatus.loading => const Center(child: CircularProgressIndicator()),
        LoadStatus.error => _ErrorView(
            message: _error,
            onRetry: _load,
            onOpenCached: _cachedUpcoming().isEmpty ? null : _openCached,
          ),
        LoadStatus.success => RefreshIndicator(
            onRefresh: () => _load(showLoader: false),
            child: _buildList(context),
          ),
      },
    );
  }

  Widget _buildList(BuildContext context) {
    final best = ForecastAnalyzer.bestHour(_hours);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      // Always: можно потянуть вниз даже при коротком списке (Pull-to-Refresh).
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (_cachedAt != null)
          Card(
            color: scheme.errorContainer,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.cloud_off_rounded),
              title: const Text('Нет сети — показан сохранённый прогноз'),
              subtitle: Text(
                  'от ${DateUtilsX.monthDay(_cachedAt!)} ${DateUtilsX.formatHour(_cachedAt!)}. Потяните вниз, чтобы обновить.'),
            ),
          ),
        Card(
          margin: EdgeInsets.zero,
          color: best == null ? null : scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(best == null ? Icons.home_rounded : Icons.directions_run_rounded,
                    size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        best == null
                            ? 'Сегодня лучше тренироваться дома'
                            : 'Лучшее время: ${DateUtilsX.weekdayName(best.time)} ${DateUtilsX.formatHour(best.time)}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(best == null
                          ? 'В ближайшие сутки нет подходящей погоды'
                          : '${best.temperature.toStringAsFixed(0)}°C, осадки ${best.precipitationChance}%, ветер ${best.windSpeed.toStringAsFixed(0)} км/ч'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Подходит: от −5 до 30 °C, осадки ≤ 40%, ветер ≤ 30 км/ч',
            style: TextStyle(fontSize: 12.5)),
        const SizedBox(height: 8),
        for (final hour in _hours) ForecastTile(hour: hour, isBest: hour == best),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onOpenCached;

  const _ErrorView({
    required this.message,
    required this.onRetry,
    this.onOpenCached,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 72, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            const Text('Не удалось загрузить прогноз',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
            if (onOpenCached != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: onOpenCached,
                icon: const Icon(Icons.offline_pin_outlined),
                label: const Text('Показать сохранённый прогноз'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
