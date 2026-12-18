/// Город для прогноза погоды.
class City {
  final String name;
  final double latitude;
  final double longitude;

  const City(this.name, this.latitude, this.longitude);

  static const List<City> all = [
    City('Almaty', 43.2389, 76.8897),
    City('Astana', 51.1694, 71.4491),
    City('Shymkent', 42.3417, 69.5901),
  ];

  static City byName(String? name) =>
      all.firstWhere((c) => c.name == name, orElse: () => all.first);
}
