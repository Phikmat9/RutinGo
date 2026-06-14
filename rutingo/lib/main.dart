import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'injection.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_colors.dart';

// Screens
import 'presentation/splash/splash_screen.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/today/today_screen.dart';
import 'presentation/today/today_cubit.dart';
import 'presentation/schedule/schedule_screen.dart';
import 'presentation/schedule/schedule_cubit.dart';

// Screens yang dipindah dari main.dart lama
import 'presentation/progress/progress_screen.dart';
import 'presentation/settings/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RutinGoApp());
}

class RutinGoApp extends StatefulWidget {
  const RutinGoApp({super.key});

  @override
  State<RutinGoApp> createState() => _RutinGoAppState();
}

class _RutinGoAppState extends State<RutinGoApp> {
  late final Future<bool> _bootstrapFuture = _bootstrap();

  Future<bool> _bootstrap() async {
    await setupServiceLocator();
    await initializeDateFormatting('id_ID');

    // Cek apakah onboarding sudah pernah dilihat
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('onboarding_seen') ?? false;
    if (!seen) {
      await prefs.setBool('onboarding_seen', true);
    }

    // Delay minimal agar splash terlihat
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    return seen; // true = langsung ke home, false = onboarding dulu
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RutinGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FutureBuilder<bool>(
        future: _bootstrapFuture,
        builder: (context, snapshot) {
          // Masih loading → tampilkan splash
          if (snapshot.connectionState != ConnectionState.done) {
            return const SplashScreen();
          }

          // Error saat bootstrap
          if (snapshot.hasError) {
            return _StartupErrorScreen(message: snapshot.error.toString());
          }

          final onboardingSeen = snapshot.data ?? false;

          // Belum pernah onboarding
          if (!onboardingSeen) {
            return const OnboardingScreen();
          }

          // Langsung ke home
          return BlocProvider(
            create: (_) => getIt<TodayCubit>()..loadToday(),
            child: const TodayScreen(),
          );
        },
      ),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => getIt<TodayCubit>()..loadToday(),
                child: const TodayScreen(),
              ),
            );

          case '/onboarding':
            return MaterialPageRoute(
              builder: (_) => const OnboardingScreen(),
            );

          case '/schedule':
            return MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => getIt<ScheduleCubit>()..loadSchedules(),
                child: const ScheduleScreen(),
              ),
            );

          case '/progress':
            return MaterialPageRoute(
              builder: (_) => const ProgressScreen(),
            );

          case '/settings':
            return MaterialPageRoute(
              builder: (_) => const SettingsScreen(),
            );

          default:
            return MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => getIt<TodayCubit>()..loadToday(),
                child: const TodayScreen(),
              ),
            );
        }
      },
    );
  }
}

// ─── Startup Error Screen ────────────────────────────────────────────────────

class _StartupErrorScreen extends StatelessWidget {
  final String message;

  const _StartupErrorScreen({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 52, color: AppColors.danger),
              const SizedBox(height: 12),
              const Text(
                'Gagal membuka RutinGo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => main(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}