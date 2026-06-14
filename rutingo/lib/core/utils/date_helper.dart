import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../presentation/widgets/app_bottom_nav.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifGlobal = true;
  bool _notifMotivasi = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            // Profile card
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  _profileCard(),
                  const SizedBox(height: 20),
                  _sectionLabel('ALARM & NOTIFIKASI'),
                  _groupCard([
                    _switchItem(
                      icon: Icons.notifications_active_outlined,
                      iconBg: AppColors.bgHealth,
                      iconColor: const Color(0xFF92400E),
                      title: 'Notifikasi Global',
                      subtitle: 'Aktifkan semua pengingat',
                      value: _notifGlobal,
                      onChanged: (v) => setState(() => _notifGlobal = v),
                    ),
                    _divider(),
                    _switchItem(
                      icon: Icons.auto_awesome_outlined,
                      iconBg: AppColors.bgTidur,
                      iconColor: AppColors.accent,
                      title: 'Notifikasi Motivasi',
                      subtitle: 'Pesan semangat harian',
                      value: _notifMotivasi,
                      onChanged: (v) => setState(() => _notifMotivasi = v),
                    ),
                    _divider(),
                    _arrowItem(
                      icon: Icons.alarm_outlined,
                      iconBg: AppColors.bgKerja,
                      iconColor: const Color(0xFF1E40AF),
                      title: 'Pengaturan Alarm',
                      subtitle: 'Nada, volume, snooze',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _sectionLabel('PREFERENSI'),
                  _groupCard([
                    _arrowItem(
                      icon: Icons.contrast,
                      iconBg: AppColors.bgTidur,
                      iconColor: AppColors.accent,
                      title: 'Tema',
                      subtitle: 'Light',
                      onTap: () {},
                    ),
                    _divider(),
                    _arrowItem(
                      icon: Icons.language,
                      iconBg: AppColors.bgOlahraga,
                      iconColor: const Color(0xFF065F46),
                      title: 'Bahasa',
                      subtitle: 'Indonesia',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _sectionLabel('DATA'),
                  _groupCard([
                    _arrowItem(
                      icon: Icons.ios_share,
                      iconBg: AppColors.bgKerja,
                      iconColor: const Color(0xFF1E40AF),
                      title: 'Export Data',
                      subtitle: 'Backup jadwal ke file',
                      onTap: () {},
                    ),
                    _divider(),
                    _arrowItem(
                      icon: Icons.delete_outline,
                      iconBg: const Color(0xFFFFDAD6),
                      iconColor: AppColors.danger,
                      title: 'Hapus Cache',
                      subtitle: '',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _sectionLabel('INFORMASI'),
                  _groupCard([
                    _arrowItem(
                      icon: Icons.info_outline,
                      iconBg: AppColors.neutralBg,
                      iconColor: AppColors.textSecondary,
                      title: 'Tentang Aplikasi',
                      subtitle: '',
                      onTap: () {},
                    ),
                    _divider(),
                    _staticItem(
                      icon: Icons.tag,
                      iconBg: AppColors.neutralBg,
                      iconColor: AppColors.textSecondary,
                      title: 'Versi Aplikasi',
                      value: 'v1.0.0',
                    ),
                  ]),
                ],
              ),
            ),
            const AppBottomNav(current: NavTab.pengaturan),
          ],
        ),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: const Row(
        children: [
          Text(
            'Pengaturan',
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

  // ─── Profile card ──────────────────────────────────────────────────────────

  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.bgTidur,
            child: const Text(
              'R',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengguna RutinGo',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Bergabung 2026',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.accent,
              side: BorderSide(
                  color: AppColors.accent.withAlpha(60), width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _groupCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(children: children),
    );
  }

  Widget _divider() => const Divider(
        height: 1,
        thickness: 0.5,
        color: AppColors.borderLight,
        indent: 16,
        endIndent: 16,
      );

  Widget _switchItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
              radius: 20,
              backgroundColor: iconBg,
              child: Icon(icon, color: iconColor, size: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary)),
                if (subtitle.isNotEmpty)
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _arrowItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
                radius: 20,
                backgroundColor: iconBg,
                child: Icon(icon, color: iconColor, size: 18)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _staticItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
              radius: 20,
              backgroundColor: iconBg,
              child: Icon(icon, color: iconColor, size: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}