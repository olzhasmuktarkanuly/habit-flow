import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

/// Тема приложения (Provider + ChangeNotifier).
/// Начальное значение читается с диска ещё до runApp(), поэтому нет «мигания».
class ThemeProvider extends ChangeNotifier {
  final StorageService _storage;
  bool _isDark;

  ThemeProvider(this._storage) : _isDark = _storage.isDarkMode;

  bool get isDark => _isDark;

  void setDark(bool value) {
    if (value == _isDark) return;
    _isDark = value;
    notifyListeners(); // все подписчики (context.watch) перерисуются
    _storage.setDarkMode(value); // и сохраняем выбор на диск
  }
}
