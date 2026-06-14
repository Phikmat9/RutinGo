import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import 'today_cubit.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late DateTime today;

  @override
  void initState() {
    super.initState();
    today = DateTime.now();
    // Cubit will load data via BlocProvider in main
  }

  // data is provided by TodayCubit

  @override
  Widget build(BuildContext context) {
    String dayName = DateFormat('EEEE', 'id_ID').format(today);
    String dateStr = DateFormat('d MMMM yyyy', 'id_ID').format(today);

    return Scaffold(
      drawer: _buildDrawer(),
      body: Stack(
        children: [
          // Main Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Header
                    _buildHeader(),
                    const SizedBox(height: 20),
                    // Greeting & Streak Badge
                    _buildGreetingRow(dayName, dateStr),
                    const SizedBox(height: 24),
                    // Progress Ring
                    _buildProgressRing(),
                    const SizedBox(height: 24),
                    // Today's Activities
                    _buildActivityList(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          // FAB Button
          Positioned(bottom: 80, right: 16, child: _buildFAB()),
          // Bottom Navigation
          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomNav()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha((0.1 * 255).round()),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.menu),
                color: AppColors.primary,
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'RutinGo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A73E8),
              ),
            ),
          ],
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.primary.withAlpha((0.6 * 255).round()),
              ],
            ),
          ),
          child: const Icon(Icons.person, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildGreetingRow(String dayName, String dateStr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, Selamat Pagi! 👋',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A1D2E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$dayName, $dateStr',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF7B8394)),
            ),
          ],
        ),
        // Streak Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFCA5A5), Color(0xFFFCD34D)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFCA5A5).withAlpha((0.3 * 255).round()),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '${context.watch<TodayCubit>().state.streak} hari',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressRing() {
    final state = context.watch<TodayCubit>().state;
    final progressPercentage = state.progressPercentage;
    final color = progressPercentage >= 80
        ? AppColors.success
        : progressPercentage >= 40
        ? AppColors.warning
        : AppColors.danger;

    final motivationalText = progressPercentage >= 80
        ? 'Luar biasa! 🎉'
        : progressPercentage >= 40
        ? 'Terus semangat! 💪'
        : 'Ayo mulai kegiatanmu! 🚀';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F9),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: progressPercentage / 100,
                  strokeWidth: 12,
                  backgroundColor: Colors.white,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$progressPercentage%',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A73E8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    motivationalText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF7B8394),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${state.completedActivities} dari ${state.totalActivities} kegiatan selesai hari ini',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF1A1D2E)),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList() {
    final state = context.watch<TodayCubit>().state;
    final items = state.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kegiatan Hari Ini',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => _navigateTo('/schedule'),
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Tidak ada kegiatan hari ini. Tambahkan jadwal terlebih dahulu.',
              style: TextStyle(color: Color(0xFF7B8394)),
            ),
          )
        else
          for (var item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildActivityCard(
                icon: Icons.event,
                itemId: item.id,
                title: item.title,
                time: item.startTime,
                isDone:
                    item.id != null && state.completedItemIds.contains(item.id),
              ),
            ),
      ],
    );
  }

  Widget _buildActivityCard({
    required IconData icon,
    required int? itemId,
    required String title,
    required String time,
    required bool isDone,
  }) {
    final statusColor = isDone ? AppColors.success : const Color(0xFF7B8394);
    final statusText = isDone ? '✓ Selesai' : '⏱ Mendatang';
    final bgColor = isDone ? const Color(0xFFF0F9FF) : const Color(0xFFFAFAFA);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone
              ? AppColors.success.withAlpha((0.2 * 255).round())
              : const Color(0xFFECEEF3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDone ? AppColors.successBg : const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF7B8394),
                  ),
                ),
              ],
            ),
          ),
          if (isDone)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            )
          else
            FilledButton.icon(
              onPressed: itemId == null
                  ? null
                  : () => context.read<TodayCubit>().markDone(itemId),
              icon: const Icon(Icons.check, size: 16),
              label: const Text('Selesai'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A73E8), Color(0xFFC084FC)],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A73E8).withAlpha((0.3 * 255).round()),
            blurRadius: 12,
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => _navigateTo('/schedule'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B7AFF).withAlpha((0.1 * 255).round()),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.today, 'Hari Ini', true, onTap: () {}),
          _buildNavItem(
            Icons.calendar_month,
            'Jadwal',
            false,
            onTap: () => _navigateTo('/schedule'),
          ),
          _buildNavItem(
            Icons.analytics,
            'Progres',
            false,
            onTap: () => _navigateTo('/progress'),
          ),
          _buildNavItem(
            Icons.settings,
            'Pengaturan',
            false,
            onTap: () => _navigateTo('/settings'),
          ),
        ],
      ),
    );
  }

  void _navigateTo(String route) {
    Navigator.pushNamed(context, route);
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withAlpha(150)],
              ),
            ),
            accountName: const Text('RutinGo User'),
            accountEmail: const Text('rutin@go.id'),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: AppColors.primary),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.today),
            title: const Text('Hari Ini'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('Jadwal'),
            onTap: () {
              Navigator.pop(context);
              _navigateTo('/schedule');
            },
          ),
          ListTile(
            leading: const Icon(Icons.analytics),
            title: const Text('Progres'),
            onTap: () {
              Navigator.pop(context);
              _navigateTo('/progress');
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Pengaturan'),
            onTap: () {
              Navigator.pop(context);
              _navigateTo('/settings');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isActive, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primary : const Color(0xFF7B8394),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isActive ? AppColors.primary : const Color(0xFF7B8394),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
