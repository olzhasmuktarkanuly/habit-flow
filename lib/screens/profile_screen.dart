import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../blocs/auth/auth_cubit.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/habits/habits_bloc.dart';
import '../blocs/habits/habits_event.dart';
import '../providers/theme_provider.dart';
import 'login_screen.dart';

/// Профиль и настройки.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить все данные?'),
        content: const Text('Все привычки и отметки будут удалены.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<HabitsBloc>().add(const ClearAllEvent());
    }
  }

  void _logout(BuildContext context) {
    context.read<AuthCubit>().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AuthCubit>().state;
    final user = auth is AuthSuccess ? auth.user : null;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                (user?.displayName.isNotEmpty ?? false)
                    ? user!.displayName[0].toUpperCase()
                    : '?',
                style: TextStyle(fontSize: 34, color: scheme.primary),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(user?.displayName ?? 'Гость',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          if (user != null && user.email.isNotEmpty)
            Text(user.email, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  value: theme.isDark,
                  // Метод-ссылка: при переключении вызовется theme.setDark(value).
                  onChanged: theme.setDark,
                  secondary: Icon(theme.isDark ? Icons.dark_mode : Icons.light_mode),
                  title: const Text('Тёмная тема'),
                  subtitle: const Text('Сохраняется на устройстве'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.auto_awesome_rounded),
                  title: const Text('Загрузить пример за 3 недели'),
                  onTap: () {
                    context.read<HabitsBloc>().add(const LoadDemoDataEvent());
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Пример добавлен')));
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_forever_rounded, color: scheme.error),
                  title: Text('Удалить все данные', style: TextStyle(color: scheme.error)),
                  onTap: () => _confirmClear(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Выйти'),
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
