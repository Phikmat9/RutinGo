import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum NavTab { beranda, jadwal, statistik, pengaturan }

class AppBottomNav extends StatelessWidget {
  final NavTab current;

  const AppBottomNav({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              iconActive: Icons.home,
              label: 'Beranda',
              active: current == NavTab.beranda,
              onTap: () => _go(context, NavTab.beranda),
            ),
            _NavItem(
              icon: Icons.calendar_month_outlined,
              iconActive: Icons.calendar_month,
              label: 'Jadwal',
              active: current == NavTab.jadwal,
              onTap: () => _go(context, NavTab.jadwal),
            ),
            // FAB tengah
            _FabItem(onTap: () => _go(context, NavTab.jadwal, add: true)),
            _NavItem(
              icon: Icons.bar_chart_outlined,
              iconActive: Icons.bar_chart,
              label: 'Statistik',
              active: current == NavTab.statistik,
              onTap: () => _go(context, NavTab.statistik),
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              iconActive: Icons.settings,
              label: 'Pengaturan',
              active: current == NavTab.pengaturan,
              onTap: () => _go(context, NavTab.pengaturan),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, NavTab tab, {bool add = false}) {
    if (tab == current && !add) return;
    switch (tab) {
      case NavTab.beranda:
        Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
      case NavTab.jadwal:
        if (add) {
          Navigator.pushNamed(context, '/schedule/add');
        } else {
          Navigator.pushNamed(context, '/schedule');
        }
      case NavTab.statistik:
        Navigator.pushNamed(context, '/progress');
      case NavTab.pengaturan:
        Navigator.pushNamed(context, '/settings');
    }
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData iconActive;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.iconActive,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.accent : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(active ? iconActive : icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
              if (active) ...[
                const SizedBox(height: 3),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FabItem extends StatelessWidget {
  final VoidCallback onTap;

  const _FabItem({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(60),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 24),
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Tambah',
            style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}