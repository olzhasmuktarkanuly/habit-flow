/// Пользователь приложения или гость (вход без аккаунта).
class AppUser {
  final String email;
  final String displayName;

  const AppUser({required this.email, required this.displayName});

  bool get isGuest => email.isEmpty;

  static const AppUser guest = AppUser(email: '', displayName: 'Гость');

  /// Имя из почты: aruzhan@narxoz.kz -> Aruzhan
  static String nameFromEmail(String email) {
    final name = email.split('@').first;
    if (name.isEmpty) return 'User';
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }
}
