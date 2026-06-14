import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'injection.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'presentation/today/today_screen.dart';
import 'presentation/today/today_cubit.dart';
import 'presentation/schedule/schedule_screen.dart';
import 'presentation/schedule/schedule_cubit.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'domain/usecases/usecases.dart';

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
  late final Future<void> _bootstrapFuture = _bootstrap();

  Future<void> _bootstrap() async {
    await setupServiceLocator();
    await initializeDateFormatting('id_ID');
    await Future<void>.delayed(const Duration(milliseconds: 1400));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RutinGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFf8f9ff),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: FutureBuilder<void>(
        future: _bootstrapFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SplashScreen();
          }

          if (snapshot.hasError) {
            return _StartupErrorScreen(message: snapshot.error.toString());
          }

          return BlocProvider(
            create: (_) => getIt<TodayCubit>()..loadToday(),
            child: const TodayScreen(),
          );
        },
      ),
      routes: {
        '/schedule': (_) => BlocProvider(
          create: (_) => getIt<ScheduleCubit>()..loadSchedules(),
          child: const ScheduleScreen(),
        ),
        '/progress': (_) => const ProgressScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 132,
                height: 132,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(28),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'RutinGo',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bangun rutinitas baikmu',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
              const Icon(
                Icons.error_outline,
                size: 52,
                color: AppColors.danger,
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal membuka RutinGo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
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
            ],
          ),
        ),
      ),
    );
  }
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late final Future<_ProgressSnapshot> _snapshot = _loadProgress();

  Future<_ProgressSnapshot> _loadProgress() async {
    final schedules = await getIt<GetAllSchedulesUseCase>().call();
    final todayItems = await getIt<GetTodayItemsUseCase>().call();
    final getLog = getIt<GetActivityLogByItemAndDateUseCase>();
    final getLogs = getIt<GetActivityLogsUseCase>();
    final streak = await getIt<GetStreakUseCase>().call();
    final today = DateTime.now();
    final todayDate = today.toString().split(' ')[0];
    final completedTodayIds = <int>{};

    for (final item in todayItems) {
      final id = item.id;
      if (id == null) continue;
      final log = await getLog.call(id, todayDate);
      if (log?.status == AppConstants.statusDone) completedTodayIds.add(id);
    }

    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 20));
    final logs = await getLogs.call(start, today);
    final doneLogs = logs
        .where((log) => log.status == AppConstants.statusDone)
        .toList();
    final activeDays = doneLogs.map((log) => log.logDate).toSet().length;
    final dayLevels = List<int>.generate(21, (index) {
      final date = start.add(Duration(days: index)).toString().split(' ')[0];
      final count = doneLogs.where((log) => log.logDate == date).length;
      if (count == 0) return 0;
      if (count == 1) return 1;
      if (count == 2) return 2;
      if (count == 3) return 3;
      return 4;
    });

    final totalToday = todayItems.length;
    final completedToday = completedTodayIds.length;
    final todayPercent = totalToday == 0
        ? 0
        : ((completedToday / totalToday) * 100).round();

    return _ProgressSnapshot(
      hasSchedules: schedules.isNotEmpty,
      todayPercent: todayPercent,
      completedToday: completedToday,
      totalToday: totalToday,
      totalCompleted: doneLogs.length,
      activeDays: activeDays,
      streak: streak,
      badgeCount: [
        streak >= 3,
        doneLogs.length >= 10,
        activeDays >= 7,
        todayPercent == 100 && totalToday > 0,
      ].where((earned) => earned).length,
      dayLevels: dayLevels,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            FutureBuilder<_ProgressSnapshot>(
              future: _snapshot,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (snapshot.hasError) {
                  return _ProgressEmptyState(
                    icon: Icons.error_outline,
                    title: 'Gagal memuat progres',
                    message: snapshot.error.toString(),
                  );
                }

                final data = snapshot.data!;
                if (!data.hasSchedules) {
                  return const _ProgressEmptyState(
                    icon: Icons.analytics_outlined,
                    title: 'Belum ada progres',
                    message:
                        'Tambahkan jadwal terlebih dahulu agar progres aktivitas dapat dihitung.',
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
                  children: [
                    const _ProgressHeader(),
                    const SizedBox(height: 24),
                    _ProgressSummaryCard(snapshot: data),
                    const SizedBox(height: 22),
                    _StatsGrid(snapshot: data),
                    const SizedBox(height: 24),
                    _WeeklyHeatmap(levels: data.dayLevels),
                    const SizedBox(height: 24),
                    _Achievements(badgeCount: data.badgeCount),
                  ],
                );
              },
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 16,
              child: _ProgressBottomNav(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressSnapshot {
  final bool hasSchedules;
  final int todayPercent;
  final int completedToday;
  final int totalToday;
  final int totalCompleted;
  final int activeDays;
  final int streak;
  final int badgeCount;
  final List<int> dayLevels;

  const _ProgressSnapshot({
    required this.hasSchedules,
    required this.todayPercent,
    required this.completedToday,
    required this.totalToday,
    required this.totalCompleted,
    required this.activeDays,
    required this.streak,
    required this.badgeCount,
    required this.dayLevels,
  });
}

class _ProgressEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _ProgressEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 54, color: AppColors.primary),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
          icon: const Icon(Icons.arrow_back),
          color: AppColors.primary,
          style: IconButton.styleFrom(backgroundColor: Colors.white),
        ),
        const Text(
          'Progres',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.gradientPrimaryStart,
          child: Icon(Icons.person, color: Colors.white),
        ),
      ],
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  final _ProgressSnapshot snapshot;

  const _ProgressSummaryCard({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(18),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 118,
            height: 118,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 118,
                  height: 118,
                  child: CircularProgressIndicator(
                    value: snapshot.todayPercent / 100,
                    strokeWidth: 12,
                    backgroundColor: const Color(0xFFF2F3F9),
                    color: snapshot.todayPercent >= 80
                        ? AppColors.success
                        : snapshot.todayPercent >= 40
                        ? AppColors.warning
                        : AppColors.danger,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${snapshot.todayPercent}%',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      'Hari ini',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  snapshot.totalToday == 0
                      ? 'Tidak ada jadwal hari ini'
                      : snapshot.todayPercent == 100
                      ? 'Semua aktivitas selesai'
                      : 'Progres hari ini',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  snapshot.totalToday == 0
                      ? 'Jadwal aktifmu tidak memiliki kegiatan untuk hari ini.'
                      : '${snapshot.completedToday} dari ${snapshot.totalToday} aktivitas selesai hari ini.',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final _ProgressSnapshot snapshot;

  const _StatsGrid({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: [
        _StatTile(
          icon: Icons.local_fire_department,
          value: '${snapshot.streak}',
          label: 'Streak Hari',
          color: AppColors.bgHealth,
        ),
        _StatTile(
          icon: Icons.check_circle,
          value: '${snapshot.totalCompleted}',
          label: 'Selesai',
          color: AppColors.bgFitness,
        ),
        _StatTile(
          icon: Icons.calendar_month,
          value: '${snapshot.activeDays}',
          label: 'Hari Aktif',
          color: AppColors.bgWork,
        ),
        _StatTile(
          icon: Icons.workspace_premium,
          value: '${snapshot.badgeCount}',
          label: 'Badge',
          color: AppColors.bgSpiritual,
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color,
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyHeatmap extends StatelessWidget {
  final List<int> levels;

  const _WeeklyHeatmap({required this.levels});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Riwayat 3 Minggu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            itemCount: levels.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemBuilder: (_, index) => DecoratedBox(
              decoration: BoxDecoration(
                color: _heatColor(levels[index]),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text(
                'Kurang',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 8),
              for (var level = 1; level <= 4; level++)
                Container(
                  width: 13,
                  height: 13,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: _heatColor(level),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              const SizedBox(width: 5),
              const Text(
                'Lengkap',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Color _heatColor(int level) {
  switch (level) {
    case 1:
      return AppColors.success.withAlpha(45);
    case 2:
      return AppColors.success.withAlpha(95);
    case 3:
      return AppColors.success.withAlpha(160);
    case 4:
      return AppColors.success;
    default:
      return const Color(0xFFF2F3F9);
  }
}

class _Achievements extends StatelessWidget {
  final int badgeCount;

  const _Achievements({required this.badgeCount});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Pencapaian',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Lihat Semua',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 92,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _Badge(
                icon: Icons.workspace_premium,
                label: 'Early Bird',
                color: AppColors.bgFitness,
                locked: badgeCount < 1,
              ),
              _Badge(
                icon: Icons.self_improvement,
                label: 'Zen Master',
                color: AppColors.bgSpiritual,
                locked: badgeCount < 2,
              ),
              _Badge(
                icon: Icons.local_fire_department,
                label: 'Hot Streak',
                color: AppColors.bgHealth,
                locked: badgeCount < 3,
              ),
              _Badge(
                icon: Icons.terminal,
                label: 'Pro Focus',
                color: AppColors.bgWork,
                locked: badgeCount < 4,
              ),
              const _Badge(
                icon: Icons.lock,
                label: '30 Days',
                color: Color(0xFFF2F3F9),
                locked: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool locked;

  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color,
            child: Icon(
              icon,
              color: locked ? AppColors.textSecondary : AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: locked ? AppColors.textSecondary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBottomNav extends StatelessWidget {
  const _ProgressBottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(242),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B7AFF).withAlpha(26),
            blurRadius: 26,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ProgressNavButton(
            icon: Icons.today_outlined,
            label: 'Today',
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
          _ProgressNavButton(
            icon: Icons.calendar_month_outlined,
            label: 'Schedule',
            onTap: () => Navigator.pushReplacementNamed(context, '/schedule'),
          ),
          const _ProgressNavButton(
            icon: Icons.analytics_outlined,
            label: 'Progress',
            active: true,
          ),
          _ProgressNavButton(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () => Navigator.pushReplacementNamed(context, '/settings'),
          ),
        ],
      ),
    );
  }
}

class _ProgressNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _ProgressNavButton({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: active ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 23,
              color: active ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isMotivationEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface.withAlpha(230),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.gradientPrimaryStart,
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              _sectionTitle('NOTIFIKASI'),
              _groupCard([
                _settingItem(
                  icon: Icons.notifications_active_outlined,
                  iconColor: const Color(0xFF743537),
                  iconBgColor: AppColors.bgHealth,
                  title: 'Suara Alarm',
                  trailing: _valueTrail('Default'),
                ),
                _divider(),
                _settingItem(
                  icon: Icons.auto_awesome_outlined,
                  iconColor: AppColors.primary,
                  iconBgColor: AppColors.bgFitness,
                  title: 'Notifikasi Motivasi',
                  trailing: Switch(
                    value: _isMotivationEnabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFE1E2E8),
                    onChanged: (value) =>
                        setState(() => _isMotivationEnabled = value),
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              _sectionTitle('TAMPILAN'),
              _groupCard([
                _settingItem(
                  icon: Icons.contrast,
                  iconColor: const Color(0xFF354484),
                  iconBgColor: AppColors.bgSpiritual,
                  title: 'Tema (Light/Dark)',
                  trailing: _valueTrail('Light'),
                ),
                _divider(),
                _settingItem(
                  icon: Icons.format_size,
                  iconColor: const Color(0xFF767681),
                  iconBgColor: AppColors.neutralBg,
                  title: 'Ukuran Font',
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              _sectionTitle('DATA'),
              _groupCard([
                _settingItem(
                  icon: Icons.ios_share,
                  iconColor: AppColors.primary,
                  iconBgColor: AppColors.bgWork,
                  title: 'Export Data',
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ),
                _divider(),
                _settingItem(
                  icon: Icons.delete_outline,
                  iconColor: AppColors.danger,
                  iconBgColor: const Color(0xFFFFDAD6),
                  title: 'Hapus Cache',
                  trailing: const Text(
                    '12.4 MB',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.gradientPrimaryStart
                            .withAlpha(50),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: const Text(
                        'Tentang Aplikasi',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'RutinGo v2.4.1 (Build 108)',
                      style: TextStyle(color: Color(0xFFC8CCD8), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: _SettingsBottomNav(),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.textSecondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _groupCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B7AFF).withAlpha(20),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _settingItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required Widget trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: iconBgColor,
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFECEEF3),
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _valueTrail(String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      ],
    );
  }
}

class _SettingsBottomNav extends StatelessWidget {
  const _SettingsBottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(242),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B7AFF).withAlpha(26),
            blurRadius: 26,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SettingsNavButton(
            icon: Icons.today_outlined,
            label: 'Today',
            onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
          _SettingsNavButton(
            icon: Icons.calendar_month_outlined,
            label: 'Schedule',
            onTap: () => Navigator.pushReplacementNamed(context, '/schedule'),
          ),
          _SettingsNavButton(
            icon: Icons.analytics_outlined,
            label: 'Progress',
            onTap: () => Navigator.pushReplacementNamed(context, '/progress'),
          ),
          const _SettingsNavButton(
            icon: Icons.settings,
            label: 'Settings',
            active: true,
          ),
        ],
      ),
    );
  }
}

class _SettingsNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _SettingsNavButton({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: active ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
            if (active) ...[
              const SizedBox(height: 3),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
