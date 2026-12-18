import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'blocs/auth/auth_cubit.dart';
import 'blocs/auth/auth_state.dart';
import 'blocs/habits/habits_bloc.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/root_screen.dart';
import 'services/auth_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Нужно перед любыми await до runApp (плагины: SharedPreferences, KeyStore).
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Читаем диск ДО runApp(): тема и привычки готовы к первому кадру.
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);

  // 2) Восстанавливаем вход из Keychain/KeyStore, чтобы сразу открыть нужный экран.
  const secureStorage = SecureStorageService();
  final authCubit = AuthCubit(
    auth: const AuthService(secureStorage),
    secureStorage: secureStorage,
  );
  await authCubit.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<HabitsBloc>(
            create: (_) => HabitsBloc(storage: storage),
          ),
        ],
        child: HabitFlowApp(
          startScreen: authCubit.state is AuthSuccess
              ? const RootScreen()
              : const LoginScreen(),
        ),
      ),
    ),
  );
}

class HabitFlowApp extends StatelessWidget {
  final Widget startScreen;

  const HabitFlowApp({super.key, required this.startScreen});

  @override
  Widget build(BuildContext context) {
    // watch: при смене темы MaterialApp перестраивается с новым themeMode.
    final isDark = context.watch<ThemeProvider>().isDark;
    return MaterialApp(
      title: 'Habit Flow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: startScreen,
    );
  }
}
