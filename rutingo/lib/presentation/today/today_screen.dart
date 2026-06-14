import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import 'today_cubit.dart';
import 'today_state.dart';
import '../widgets/app_bottom_nav.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final DateTime _today = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final dayName = DateFormat('EEEE', 'id_ID').format(_today);
    final dateStr = DateFormat('d MMMM yyyy', 'id_ID').format(_today);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // ── Header indigo ──────────────────────────────────────
          _TodayHeader(dayName: dayName, dateStr: dateStr),

          // ── Content ────────────────────────────────────────────
          Expanded(
            child: BlocBuilder<TodayCubit, TodayState>(
              builder: (context, state) {
                if (state.status == TodayStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  );
                }
                if (state.status == TodayStatus.error) {
                  return _ErrorState(message: state.errorMessage ?? '');
                }
                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () => context.read<TodayCubit>().loadToday(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    children: [
                      const SizedBox(height: 16),
                      _ActivityList(state: state),
                      const SizedBox(height: 16),
                    ],
                  ),
                );
              },
            ),
          ),

          // ── Bottom nav ─────────────────────────────────────────
          const AppBottomNav(current: NavTab.beranda),
        ],
      ),
    );
  }
}

// ─── Header dengan progress ring ─────────────────────────────────────────────

class _TodayHeader extends StatelessWidget {
  final String dayName;
  final String dateStr;

  const _TodayHeader({required this.dayName, required this.dateStr});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        final pct = state.progressPercentage;
        final ringColor = pct >= 80
            ? AppColors.success
            : pct >= 40
                ? AppColors.warning
                : AppColors.accentLight;

        return Container(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: nama + avatar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang 👋',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withAlpha(140),
                            ),
                          ),
                          const Text(
                            'RutinGo',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      // Streak badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFCA5A5), Color(0xFFFCD34D)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_fire_department,
                                color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${state.streak} hari',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$dayName, $dateStr',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withAlpha(120),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Progress ring + stats
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        // Ring
                        SizedBox(
                          width: 72,
                          height: 72,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 72,
                                height: 72,
                                child: CircularProgressIndicator(
                                  value: pct / 100,
                                  strokeWidth: 7,
                                  backgroundColor: Colors.white.withAlpha(40),
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(ringColor),
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pct == 100
                                    ? 'Semua selesai! 🎉'
                                    : pct >= 40
                                        ? 'Terus semangat! 💪'
                                        : 'Ayo mulai kegiatanmu! 🚀',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${state.completedActivities} dari ${state.totalActivities} kegiatan selesai',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withAlpha(160),
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Stat pills
                              Row(
                                children: [
                                  _StatPill(
                                    label: 'Selesai',
                                    value: '${state.completedActivities}',
                                    bg: Colors.white.withAlpha(30),
                                    valueColor: const Color(0xFF6EE7B7),
                                  ),
                                  const SizedBox(width: 6),
                                  _StatPill(
                                    label: 'Segera',
                                    value:
                                        '${state.totalActivities - state.completedActivities}',
                                    bg: Colors.white.withAlpha(30),
                                    valueColor: const Color(0xFFFCD34D),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color valueColor;

  const _StatPill({
    required this.label,
    required this.value,
    required this.bg,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withAlpha(160),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Activity List ────────────────────────────────────────────────────────────

class _ActivityList extends StatelessWidget {
  final TodayState state;

  const _ActivityList({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Kegiatan Hari Ini',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/schedule'),
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (state.items.isEmpty)
          _EmptyActivities()
        else
          ...state.items.map((item) {
            final isDone = item.id != null &&
                state.completedItemIds.contains(item.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ActivityCard(
                itemId: item.id,
                title: item.title,
                time: item.startTime,
                duration: item.durationMinutes,
                iconName: item.iconName,
                colorHex: item.colorHex,
                isDone: isDone,
              ),
            );
          }),
      ],
    );
  }
}

class _EmptyActivities extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Icon(Icons.calendar_today_outlined,
              size: 40, color: AppColors.accent.withAlpha(120)),
          const SizedBox(height: 10),
          const Text(
            'Tidak ada kegiatan hari ini',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tambahkan jadwal terlebih dahulu.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/schedule'),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Tambah Jadwal'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              textStyle: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final int? itemId;
  final String title;
  final String time;
  final int duration;
  final String? iconName;
  final String? colorHex;
  final bool isDone;

  const _ActivityCard({
    required this.itemId,
    required this.title,
    required this.time,
    required this.duration,
    required this.iconName,
    required this.colorHex,
    required this.isDone,
  });

  Color get _cardBg => isDone ? AppColors.successBg : AppColors.cardSurface;
  Color get _borderColor =>
      isDone ? AppColors.success.withAlpha(60) : AppColors.border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor, width: 0.5),
      ),
      child: Row(
        children: [
          // Ikon kategori
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_iconData, color: _iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDone
                        ? AppColors.successText
                        : AppColors.textPrimary,
                    decoration:
                        isDone ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.successText,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.access_time,
                        size: 11, color: AppColors.textSecondary),
                    const SizedBox(width: 3),
                    Text(
                      '$time  •  $duration menit',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Badge status
                _StatusBadge(isDone: isDone),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Tombol aksi
          if (isDone)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.check,
                  color: AppColors.success, size: 20),
            )
          else
            FilledButton(
              onPressed: itemId == null
                  ? null
                  : () => context.read<TodayCubit>().markDone(itemId!),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Selesai',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Color get _iconBg {
    if (colorHex != null) {
      try {
        return Color(
            int.parse(colorHex!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }
    return AppColors.bgTidur;
  }

  Color get _iconColor => isDone ? AppColors.success : AppColors.accent;

  IconData get _iconData {
    switch (iconName) {
      case 'wb_sunny':
        return Icons.wb_sunny_outlined;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'self_improvement':
        return Icons.self_improvement;
      case 'menu_book':
        return Icons.menu_book;
      case 'mosque':
        return Icons.mosque;
      case 'restaurant':
        return Icons.restaurant;
      case 'shower':
        return Icons.shower;
      case 'alarm':
        return Icons.alarm;
      case 'work':
        return Icons.work_outline;
      case 'directions_run':
        return Icons.directions_run;
      default:
        return Icons.task_alt;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isDone;

  const _StatusBadge({required this.isDone});

  @override
  Widget build(BuildContext context) {
    if (isDone) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.success.withAlpha(30),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Selesai',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.successText,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Segera',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.warningText,
        ),
      ),
    );
  }
}

// ─── Error & Empty ────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
            const SizedBox(height: 12),
            const Text(
              'Gagal memuat data',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<TodayCubit>().loadToday(),
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}