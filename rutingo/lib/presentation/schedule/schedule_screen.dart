import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/usecases.dart';
import '../../injection.dart';
import 'schedule_cubit.dart';
import 'schedule_state.dart';
import '../widgets/app_bottom_nav.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _filter = 'Semua';
  final Set<int> _inactiveIds = {};

  void _openAddSchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ScheduleCubit>(),
          child: const AddScheduleScreen(),
        ),
      ),
    ).then((result) {
      if (result == true) {
        context.read<ScheduleCubit>().loadSchedules();
      }
    });
  }

  void _openEditSchedule(ScheduleEntity schedule) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ScheduleCubit>(),
          child: EditScheduleScreen(schedule: schedule),
        ),
      ),
    ).then((result) {
      if (result == true) {
        context.read<ScheduleCubit>().loadSchedules();
      }
    });
  }

  Future<void> _deleteSchedule(ScheduleEntity schedule) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Jadwal?',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Jadwal "${schedule.name}" dan semua kegiatannya akan dihapus permanen.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && schedule.id != null) {
      await getIt<DeleteScheduleUseCase>().call(schedule.id!);
      if (mounted) context.read<ScheduleCubit>().loadSchedules();
    }
  }

  List<ScheduleEntity> _filtered(List<ScheduleEntity> all) {
    if (_filter == 'Aktif') {
      return all.where((s) => !_inactiveIds.contains(s.id)).toList();
    }
    if (_filter == 'Nonaktif') {
      return all.where((s) => _inactiveIds.contains(s.id)).toList();
    }
    return all;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // ── Header ─────────────────────────────────────────────
          _ScheduleHeader(onAddTap: _openAddSchedule),

          // ── Filter chips ───────────────────────────────────────
          _FilterRow(
            selected: _filter,
            onChanged: (v) => setState(() => _filter = v),
          ),

          // ── List ───────────────────────────────────────────────
          Expanded(
            child: BlocBuilder<ScheduleCubit, ScheduleState>(
              builder: (context, state) {
                if (state.status == ScheduleStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  );
                }
                if (state.status == ScheduleStatus.error) {
                  return _EmptyState(
                    icon: Icons.error_outline,
                    title: 'Gagal memuat jadwal',
                    message: state.error ?? 'Coba muat ulang.',
                  );
                }

                final list = _filtered(state.schedules);
                if (list.isEmpty) {
                  return _EmptyState(
                    icon: Icons.calendar_month_outlined,
                    title: 'Belum ada jadwal',
                    message:
                        'Tambahkan rutinitas pertama agar kegiatan harianmu lebih tertata.',
                    action: FilledButton.icon(
                      onPressed: _openAddSchedule,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Tambah Jadwal'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.accent,
                  onRefresh: () =>
                      context.read<ScheduleCubit>().loadSchedules(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final schedule = list[index];
                      final isActive =
                          !_inactiveIds.contains(schedule.id);
                      return _ScheduleCard(
                        schedule: schedule,
                        index: index,
                        isActive: isActive,
                        onToggle: (v) => setState(() {
                          if (v) {
                            _inactiveIds.remove(schedule.id);
                          } else if (schedule.id != null) {
                            _inactiveIds.add(schedule.id!);
                          }
                        }),
                        onEdit: () => _openEditSchedule(schedule),
                        onDelete: () => _deleteSchedule(schedule),
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // ── Bottom nav ─────────────────────────────────────────
          const AppBottomNav(current: NavTab.jadwal),
        ],
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _ScheduleHeader extends StatelessWidget {
  final VoidCallback onAddTap;

  const _ScheduleHeader({required this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jadwal Saya',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Kelola rutinitas harianmu',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onAddTap,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Filter row ───────────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _FilterRow({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: ['Semua', 'Aktif', 'Nonaktif'].map((label) {
          final active = selected == label;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(label),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.accent
                      : Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active
                        ? Colors.white
                        : Colors.white.withAlpha(180),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Schedule Card ────────────────────────────────────────────────────────────

class _ScheduleCard extends StatelessWidget {
  final ScheduleEntity schedule;
  final int index;
  final bool isActive;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ScheduleCard({
    required this.schedule,
    required this.index,
    required this.isActive,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final style = _cardStyle(index);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          // ── Main row ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Ikon
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: style.bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(style.icon, color: style.iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schedule.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_formatDays(schedule.activeDays)}  •  ${schedule.description ?? 'Belum ada kegiatan'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Toggle
                Switch(
                  value: isActive,
                  onChanged: onToggle,
                  activeColor: AppColors.accent,
                ),
              ],
            ),
          ),

          // ── Divider ──────────────────────────────────────────
          const Divider(height: 1, color: AppColors.borderLight),

          // ── Action buttons ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                // Edit
                Expanded(
                  child: TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Edit'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 20,
                  color: AppColors.borderLight,
                ),
                // Detail
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _showDetail(context),
                    icon: const Icon(Icons.info_outline, size: 15),
                    label: const Text('Detail'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 20,
                  color: AppColors.borderLight,
                ),
                // Hapus
                Expanded(
                  child: TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 15),
                    label: const Text('Hapus'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ScheduleDetailSheet(schedule: schedule),
    );
  }
}

// ─── Detail Bottom Sheet ──────────────────────────────────────────────────────

class _ScheduleDetailSheet extends StatelessWidget {
  final ScheduleEntity schedule;

  const _ScheduleDetailSheet({required this.schedule});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            schedule.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: 'Hari aktif',
            value: _formatDays(schedule.activeDays),
          ),
          const SizedBox(height: 10),
          _DetailRow(
            icon: Icons.info_outline,
            label: 'Deskripsi',
            value: schedule.description ?? '-',
          ),
          const SizedBox(height: 10),
          _DetailRow(
            icon: Icons.toggle_on_outlined,
            label: 'Status',
            value: schedule.isActive ? 'Aktif' : 'Nonaktif',
            valueColor: schedule.isActive
                ? AppColors.success
                : AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          _DetailRow(
            icon: Icons.access_time,
            label: 'Dibuat',
            value: _formatDate(schedule.createdAt),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Tutup'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
              fontSize: 13, color: AppColors.textSecondary),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Add Schedule Screen ──────────────────────────────────────────────────────

class AddScheduleScreen extends StatefulWidget {
  const AddScheduleScreen({super.key});

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final _nameController = TextEditingController();
  final List<_ActivityDraftController> _activities = [
    _ActivityDraftController(),
  ];
  final Set<int> _activeDays = {0, 2};
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    for (final a in _activities) {
      a.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama jadwal belum diisi')),
      );
      return;
    }
    setState(() => _isSaving = true);
    final drafts = _activities
        .where((a) => a.title.text.trim().isNotEmpty)
        .map((a) => ScheduleItemDraft(
              title: a.title.text,
              description: a.note.text,
              startTime: a.time,
              durationMinutes: a.duration,
              iconName: a.iconName,
              colorHex: a.colorHex,
            ))
        .toList();

    try {
      await context.read<ScheduleCubit>().addSchedule(
            name,
            description: drafts.isEmpty
                ? 'Jadwal tanpa kegiatan'
                : '${drafts.length} kegiatan',
            activeDays: _activeDays.toList()..sort(),
            items: drafts,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Header
          Container(
            color: AppColors.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Expanded(
                      child: Text(
                        'Tambah Jadwal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Form
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                _formCard([
                  _LabeledField(
                    label: 'Nama Jadwal',
                    child: TextField(
                      controller: _nameController,
                      decoration: _inputDeco('Misal: Rutinitas Pagi'),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                _formCard([
                  _DayPicker(
                    activeDays: _activeDays,
                    onChanged: () => setState(() {}),
                  ),
                ]),
                const SizedBox(height: 16),
                const Text(
                  'Daftar Kegiatan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _activities.length; i++) ...[
                  _ActivityEditor(
                    controller: _activities[i],
                    canRemove: _activities.length > 1,
                    onRemove: () {
                      final removed = _activities.removeAt(i);
                      removed.dispose();
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton.icon(
                  onPressed: () => setState(
                      () => _activities.add(_ActivityDraftController())),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Tambah Kegiatan Lain'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: BorderSide(
                        color: AppColors.accent.withAlpha(80), width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(
              top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: FilledButton.icon(
          onPressed: _isSaving ? null : _save,
          icon: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.check_circle_outline, size: 18),
          label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Jadwal & Kegiatan'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

// ─── Edit Schedule Screen ─────────────────────────────────────────────────────

class EditScheduleScreen extends StatefulWidget {
  final ScheduleEntity schedule;

  const EditScheduleScreen({super.key, required this.schedule});

  @override
  State<EditScheduleScreen> createState() => _EditScheduleScreenState();
}

class _EditScheduleScreenState extends State<EditScheduleScreen> {
  late final TextEditingController _nameController;
  late Set<int> _activeDays;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.schedule.name);
    _activeDays = Set<int>.from(widget.schedule.activeDays ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama jadwal belum diisi')),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final updated = ScheduleEntity(
        id: widget.schedule.id,
        name: name,
        description: widget.schedule.description,
        isActive: widget.schedule.isActive,
        activeDays: _activeDays.toList()..sort(),
        createdAt: widget.schedule.createdAt,
        updatedAt: DateTime.now(),
        templateId: widget.schedule.templateId,
      );
      await getIt<UpdateScheduleUseCase>().call(updated);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Header
          Container(
            color: AppColors.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Expanded(
                      child: Text(
                        'Edit Jadwal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Form
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                _formCard([
                  _LabeledField(
                    label: 'Nama Jadwal',
                    child: TextField(
                      controller: _nameController,
                      decoration: _inputDeco('Nama jadwal'),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                _formCard([
                  _DayPicker(
                    activeDays: _activeDays,
                    onChanged: () => setState(() {}),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(
              top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: FilledButton.icon(
          onPressed: _isSaving ? null : _save,
          icon: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.check_circle_outline, size: 18),
          label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Perubahan'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

// ─── Shared Widgets ───────────────────────────────────────────────────────────

Widget _formCard(List<Widget> children) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border, width: 0.5),
    ),
    child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

InputDecoration _inputDeco(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textHint),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );

class _DayPicker extends StatelessWidget {
  final Set<int> activeDays;
  final VoidCallback onChanged;

  const _DayPicker({required this.activeDays, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hari Aktif',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (i) {
            final active = activeDays.contains(i);
            return GestureDetector(
              onTap: () {
                if (active) {
                  activeDays.remove(i);
                } else {
                  activeDays.add(i);
                }
                onChanged();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: active ? AppColors.accent : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active
                        ? AppColors.accent
                        : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: active
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ActivityDraftController {
  final title = TextEditingController();
  final note = TextEditingController();
  String time = '06:00';
  int duration = 15;
  String iconName = 'wb_sunny';
  String colorHex = '#FEF3C7';

  void dispose() {
    title.dispose();
    note.dispose();
  }
}

class _ActivityEditor extends StatefulWidget {
  final _ActivityDraftController controller;
  final bool canRemove;
  final VoidCallback onRemove;

  const _ActivityEditor({
    required this.controller,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  State<_ActivityEditor> createState() => _ActivityEditorState();
}

class _ActivityEditorState extends State<_ActivityEditor> {
  final _icons = const [
    _IconOption(Icons.wb_sunny, AppColors.bgMakan, '#FEF3C7', 'wb_sunny'),
    _IconOption(Icons.fitness_center, AppColors.bgOlahraga, '#DCFCE7',
        'fitness_center'),
    _IconOption(Icons.self_improvement, AppColors.bgTidur, '#EDE9FE',
        'self_improvement'),
    _IconOption(Icons.menu_book, AppColors.bgKerja, '#DBEAFE', 'menu_book'),
    _IconOption(Icons.mosque, AppColors.bgBelajar, '#FCE7F3', 'mosque'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Detail Kegiatan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (widget.canRemove)
                IconButton(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.close, size: 18),
                  color: AppColors.textSecondary,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: widget.controller.title,
            decoration: _inputDeco('Nama kegiatan'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: widget.controller.note,
            minLines: 2,
            maxLines: 3,
            decoration: _inputDeco('Catatan (opsional)'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TimeButton(
                  value: widget.controller.time,
                  onTap: _pickTime,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: widget.controller.duration,
                  decoration: _inputDeco('Durasi'),
                  items: const [
                    DropdownMenuItem(value: 15, child: Text('15 Menit')),
                    DropdownMenuItem(value: 30, child: Text('30 Menit')),
                    DropdownMenuItem(value: 60, child: Text('1 Jam')),
                  ],
                  onChanged: (v) =>
                      setState(() => widget.controller.duration = v ?? 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Ikon Kegiatan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _icons.map((opt) {
              final sel = widget.controller.iconName == opt.name;
              return GestureDetector(
                onTap: () => setState(() {
                  widget.controller.iconName = opt.name;
                  widget.controller.colorHex = opt.hex;
                }),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: opt.bg,
                    shape: BoxShape.circle,
                    border: sel
                        ? Border.all(color: AppColors.accent, width: 2)
                        : null,
                  ),
                  child: Icon(
                    opt.icon,
                    size: 20,
                    color: sel
                        ? AppColors.accent
                        : AppColors.textSecondary,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime() async {
    final parts = widget.controller.time.split(':');
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      ),
    );
    if (result != null) {
      setState(() {
        widget.controller.time =
            '${result.hour.toString().padLeft(2, '0')}:${result.minute.toString().padLeft(2, '0')}';
      });
    }
  }
}

class _IconOption {
  final IconData icon;
  final Color bg;
  final String hex;
  final String name;

  const _IconOption(this.icon, this.bg, this.hex, this.name);
}

class _TimeButton extends StatelessWidget {
  final String value;
  final VoidCallback onTap;

  const _TimeButton({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time,
                size: 16, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.accent.withAlpha(120)),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

String _formatDays(List<int>? days) {
  if (days == null || days.isEmpty) return 'Setiap Hari';
  const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  if (days.length == 7) return 'Setiap Hari';
  return days.map((d) => labels[d.clamp(0, 6)]).join(', ');
}

class _CardStyle {
  final IconData icon;
  final Color bg;
  final Color iconColor;

  const _CardStyle(this.icon, this.bg, this.iconColor);
}

_CardStyle _cardStyle(int index) {
  const styles = [
    _CardStyle(Icons.wb_sunny_outlined, AppColors.bgMakan, AppColors.icMakan),
    _CardStyle(Icons.work_outline, AppColors.bgKerja, AppColors.icKerja),
    _CardStyle(Icons.fitness_center_outlined, AppColors.bgOlahraga,
        AppColors.icOlahraga),
    _CardStyle(
        Icons.self_improvement_outlined, AppColors.bgTidur, AppColors.icTidur),
    _CardStyle(Icons.menu_book, AppColors.bgBelajar, AppColors.icBelajar),
  ];
  return styles[index % styles.length];
}