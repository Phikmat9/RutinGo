import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/usecases/usecases.dart';
import '../../injection.dart';
import '../widgets/app_bottom_nav.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late final Future<_ProgressSnapshot> _snapshot = _loadProgress();

  Future<_ProgressSnapshot> _loadProgress() async {
    final todayItems = await getIt<GetTodayItemsUseCase>().call();
    final getLog = getIt<GetActivityLogByItemAndDateUseCase>();
    final getLogs = getIt<GetActivityLogsUseCase>();
    final streak = await getIt<GetStreakUseCase>().call();
    final schedules = await getIt<GetAllSchedulesUseCase>().call();
    final today = DateTime.now();
    final todayDate = today.toString().split(' ')[0];
    final completedTodayIds = <int>{};

    for (final item in todayItems) {
      final id = item.id;
      if (id == null) continue;
      final log = await getLog.call(id, todayDate);
      if (log?.status == AppConstants.statusDone) completedTodayIds.add(id);
    }

    final start = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 20));
    final logs = await getLogs.call(start, today);
    final doneLogs =
        logs.where((l) => l.status == AppConstants.statusDone).toList();
    final activeDays = doneLogs.map((l) => l.logDate).toSet().length;

    final dayLevels = List<int>.generate(21, (index) {
      final date =
          start.add(Duration(days: index)).toString().split(' ')[0];
      final count = doneLogs.where((l) => l.logDate == date).length;
      if (count == 0) return 0;
      if (count == 1) return 1;
      if (count == 2) return 2;
      if (count == 3) return 3;
      return 4;
    });

    final total = todayItems.length;
    final completed = completedTodayIds.length;
    final todayPercent =
        total == 0 ? 0 : ((completed / total) * 100).round();

    return _ProgressSnapshot(
      hasSchedules: schedules.isNotEmpty,
      todayPercent: todayPercent,
      completedToday: completed,
      totalToday: total,
      totalCompleted: doneLogs.length,
      activeDays: activeDays,
      streak: streak,
      badgeCount: [
        streak >= 3,
        doneLogs.length >= 10,
        activeDays >= 7,
        todayPercent == 100 && total > 0,
      ].where((e) => e).length,
      dayLevels: dayLevels,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            // Content
            Expanded(
              child: FutureBuilder<_ProgressSnapshot>(
                future: _snapshot,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.accent),
                    );
                  }
                  if (snap.hasError) {
                    return _EmptyState(
                      icon: Icons.error_outline,
                      title: 'Gagal memuat progres',
                      message: snap.error.toString(),
                    );
                  }
                  final data = snap.data!;
                  if (!data.hasSchedules) {
                    return const _EmptyState(
                      icon: Icons.analytics_outlined,
                      title: 'Belum ada progres',
                      message:
                          'Tambahkan jadwal agar progres aktivitas dapat dihitung.',
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      _SummaryCard(data: data),
                      const SizedBox(height: 16),
                      _StatsGrid(data: data),
                      const SizedBox(height: 16),
                      _WeeklyHeatmap(levels: data.dayLevels),
                      const SizedBox(height: 16),
                      _Achievements(badgeCount: data.badgeCount),
                    ],
                  );
                },
              ),
            ),
            // Bottom nav
            const AppBottomNav(current: NavTab.statistik),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withAlpha(30),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Statistik Progres',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Snapshot ────────────────────────────────────────────────────────────────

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

// ─── Widgets ─────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: AppColors.accent),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final _ProgressSnapshot data;

  const _SummaryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final color = data.todayPercent >= 80
        ? AppColors.success
        : data.todayPercent >= 40
            ? AppColors.warning
            : AppColors.danger;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: data.todayPercent / 100,
                    strokeWidth: 10,
                    backgroundColor: const Color(0xFFF2F3F9),
                    color: color,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${data.todayPercent}%',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text('Hari ini',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.totalToday == 0
                      ? 'Tidak ada jadwal'
                      : data.todayPercent == 100
                          ? 'Semua selesai! 🎉'
                          : 'Progres hari ini',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data.totalToday == 0
                      ? 'Tidak ada jadwal aktif hari ini.'
                      : '${data.completedToday} dari ${data.totalToday} aktivitas selesai.',
                  style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.textSecondary),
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
  final _ProgressSnapshot data;

  const _StatsGrid({required this.data});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.9,
      children: [
        _StatTile(
            icon: Icons.local_fire_department,
            value: '${data.streak}',
            label: 'Streak Hari',
            bg: AppColors.bgHealth),
        _StatTile(
            icon: Icons.check_circle,
            value: '${data.totalCompleted}',
            label: 'Total Selesai',
            bg: AppColors.bgOlahraga),
        _StatTile(
            icon: Icons.calendar_month,
            value: '${data.activeDays}',
            label: 'Hari Aktif',
            bg: AppColors.bgKerja),
        _StatTile(
            icon: Icons.workspace_premium,
            value: '${data.badgeCount}',
            label: 'Badge',
            bg: AppColors.bgTidur),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color bg;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: bg,
            child: Icon(icon, color: AppColors.accent, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Riwayat 3 Minggu',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          GridView.builder(
            itemCount: levels.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
            ),
            itemBuilder: (_, i) => DecoratedBox(
              decoration: BoxDecoration(
                color: _heatColor(levels[i]),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('Kurang',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(width: 6),
              for (var l = 1; l <= 4; l++)
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: _heatColor(l),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              const Text('Lengkap',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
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
        const Text('Pencapaian',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        SizedBox(
          height: 88,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _Badge(
                  icon: Icons.workspace_premium,
                  label: 'Early Bird',
                  bg: AppColors.bgHealth,
                  locked: badgeCount < 1),
              _Badge(
                  icon: Icons.self_improvement,
                  label: 'Zen Master',
                  bg: AppColors.bgTidur,
                  locked: badgeCount < 2),
              _Badge(
                  icon: Icons.local_fire_department,
                  label: 'Hot Streak',
                  bg: AppColors.bgMakan,
                  locked: badgeCount < 3),
              _Badge(
                  icon: Icons.terminal,
                  label: 'Pro Focus',
                  bg: AppColors.bgKerja,
                  locked: badgeCount < 4),
              const _Badge(
                  icon: Icons.lock,
                  label: '30 Days',
                  bg: Color(0xFFF2F3F9),
                  locked: true),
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
  final Color bg;
  final bool locked;

  const _Badge({
    required this.icon,
    required this.label,
    required this.bg,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: bg,
            child: Icon(icon,
                color:
                    locked ? AppColors.textSecondary : AppColors.accent,
                size: 26),
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11,
                  color: locked
                      ? AppColors.textSecondary
                      : AppColors.textPrimary)),
        ],
      ),
    );
  }
}