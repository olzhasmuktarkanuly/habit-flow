/// Вспомогательные функции для дат.
/// Дни храним строкой 'YYYY-MM-DD': так проще сохранять в JSON
/// и не мешают часы, минуты и часовые пояса.
class DateUtilsX {
  const DateUtilsX._();

  /// Дата без времени (полночь).
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Сдвиг на N дней через конструктор DateTime, а не через Duration:
  /// при переходе на летнее время в сутках бывает 23 или 25 часов.
  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static String dayKey(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  static DateTime parseDayKey(String key) {
    final parts = key.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Понедельник недели, в которую попадает дата.
  static DateTime mondayOfWeek(DateTime d) =>
      addDays(dateOnly(d), -(d.weekday - DateTime.monday));

  static const List<String> _months = [
    'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
    'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
  ];

  static const List<String> _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  /// 16 дек
  static String monthDay(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  /// Пн, Вт …
  static String weekdayName(DateTime d) => _weekdays[d.weekday - 1];

  /// 07:00
  static String formatHour(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:00';
}
