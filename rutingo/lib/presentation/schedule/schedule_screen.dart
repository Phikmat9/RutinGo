import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/entities.dart';
import 'schedule_cubit.dart';
import 'schedule_state.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _filter = 'Semua';
  final Set<int> _inactiveIds = {};

  @override
  void initState() {
    super.initState();
    context.read<ScheduleCubit>().loadSchedules();
  }

  Future<void> _openAddSchedule() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ScheduleCubit>(),
          child: const AddScheduleScreen(),
        ),
      ),
    );

    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal baru berhasil disimpan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => context.read<ScheduleCubit>().loadSchedules(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _Header(
                      onMenuTap: () => Navigator.maybePop(context),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 18)),
                  const SliverToBoxAdapter(child: _ScreenTitle()),
                  SliverToBoxAdapter(
                    child: _FilterChips(
                      selected: _filter,
                      onChanged: (value) => setState(() => _filter = value),
                    ),
                  ),
                  BlocBuilder<ScheduleCubit, ScheduleState>(
                    builder: (context, state) {
                      if (state.status == ScheduleStatus.loading) {
                        return const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }

                      if (state.status == ScheduleStatus.error) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyState(
                            icon: Icons.error_outline,
                            title: 'Gagal memuat jadwal',
                            message:
                                state.error ??
                                'Silakan coba muat ulang halaman ini.',
                          ),
                        );
                      }

                      final schedules = _filteredSchedules(state.schedules);
                      if (schedules.isEmpty) {
                        return const SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyState(
                            icon: Icons.calendar_month,
                            title: 'Belum ada jadwal',
                            message:
                                'Tambahkan rutinitas pertama agar kegiatan harianmu lebih tertata.',
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 160),
                        sliver: SliverList.separated(
                          itemCount: schedules.length,
                          separatorBuilder: (_, ignored) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final schedule = schedules[index];
                            final active = !_inactiveIds.contains(schedule.id);
                            return _ScheduleCard(
                              schedule: schedule,
                              index: index,
                              isActive: active,
                              onToggle: (value) {
                                if (schedule.id == null) return;
                                setState(() {
                                  if (value) {
                                    _inactiveIds.remove(schedule.id);
                                  } else {
                                    _inactiveIds.add(schedule.id!);
                                  }
                                });
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 96,
            child: _GradientFab(onTap: _openAddSchedule),
          ),
          const Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: _BottomNav(active: 'Jadwal'),
          ),
        ],
      ),
    );
  }

  List<ScheduleEntity> _filteredSchedules(List<ScheduleEntity> schedules) {
    if (_filter == 'Aktif') {
      return schedules
          .where((schedule) => !_inactiveIds.contains(schedule.id))
          .toList();
    }
    if (_filter == 'Nonaktif') {
      return schedules
          .where((schedule) => _inactiveIds.contains(schedule.id))
          .toList();
    }
    return schedules;
  }
}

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
    for (final activity in _activities) {
      activity.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama jadwal belum diisi')));
      return;
    }

    setState(() => _isSaving = true);
    final drafts = _activities
        .where((activity) => activity.title.text.trim().isNotEmpty)
        .map(
          (activity) => ScheduleItemDraft(
            title: activity.title.text,
            description: activity.note.text,
            startTime: activity.time,
            durationMinutes: activity.duration,
            iconName: activity.iconName,
            colorHex: activity.colorHex,
          ),
        )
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
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan jadwal: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 124),
              children: [
                _AddHeader(onBack: () => Navigator.pop(context)),
                const SizedBox(height: 28),
                _LabeledField(
                  label: 'Nama Jadwal',
                  child: TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecoration('Misal: Rutinitas Pagi'),
                  ),
                ),
                const SizedBox(height: 18),
                _DayPicker(
                  activeDays: _activeDays,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: 26),
                const Text(
                  'Daftar Kegiatan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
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
                  const SizedBox(height: 14),
                ],
                OutlinedButton.icon(
                  onPressed: () => setState(
                    () => _activities.add(_ActivityDraftController()),
                  ),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Tambah Kegiatan Lain'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                      color: Color(0xFFC6C5D2),
                      width: 1.5,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: _SaveButton(
                isSaving: _isSaving,
                onTap: _isSaving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onMenuTap;

  const _Header({required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onMenuTap,
            icon: const Icon(Icons.menu),
            color: AppColors.primary,
            style: IconButton.styleFrom(backgroundColor: Colors.white),
          ),
          const Text(
            'RutinGo',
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
      ),
    );
  }
}

class _ScreenTitle extends StatelessWidget {
  const _ScreenTitle();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jadwal Saya',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Kelola semua rutinitas harianmu di sini.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _FilterChips({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Row(
        children: ['Semua', 'Aktif', 'Nonaktif'].map((label) {
          final active = selected == label;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: active,
              onSelected: (_) => onChanged(label),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.textSecondary,
              ),
              selectedColor: AppColors.gradientPrimaryStart,
              backgroundColor: Colors.white,
              showCheckmark: false,
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final ScheduleEntity schedule;
  final int index;
  final bool isActive;
  final ValueChanged<bool> onToggle;

  const _ScheduleCard({
    required this.schedule,
    required this.index,
    required this.isActive,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final style = _categoryStyle(index);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: style.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(style.icon, color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatDays(schedule.activeDays)}  •  ${schedule.description ?? 'Belum ada kegiatan'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isActive,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primary,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFE1E2E8),
                onChanged: onToggle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryStyle {
  final IconData icon;
  final Color background;

  const _CategoryStyle(this.icon, this.background);
}

_CategoryStyle _categoryStyle(int index) {
  final styles = [
    const _CategoryStyle(Icons.wb_sunny_outlined, AppColors.bgHealth),
    const _CategoryStyle(Icons.work_outline, AppColors.bgWork),
    const _CategoryStyle(Icons.fitness_center_outlined, AppColors.bgFitness),
    const _CategoryStyle(
      Icons.self_improvement_outlined,
      AppColors.bgSpiritual,
    ),
  ];
  return styles[index % styles.length];
}

String _formatDays(List<int>? days) {
  if (days == null || days.isEmpty) return 'Setiap Hari';
  const labels = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
  if (days.length == 7) return 'Setiap Hari';
  return days.map((day) => labels[day.clamp(0, 6)]).join(' ');
}

class _GradientFab extends StatelessWidget {
  final VoidCallback onTap;

  const _GradientFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.gradientPrimaryStart,
            AppColors.gradientPrimaryEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(45),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: const Icon(Icons.add, size: 30),
        color: Colors.white,
        padding: const EdgeInsets.all(14),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final String active;

  const _BottomNav({required this.active});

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
          _NavButton(
            icon: Icons.today_outlined,
            label: 'Today',
            active: active == 'Today',
            route: '/',
          ),
          _NavButton(
            icon: Icons.calendar_month_outlined,
            label: 'Schedule',
            active: active == 'Jadwal',
            route: '/schedule',
          ),
          _NavButton(
            icon: Icons.analytics_outlined,
            label: 'Progress',
            active: active == 'Progress',
            route: '/progress',
          ),
          _NavButton(
            icon: Icons.settings_outlined,
            label: 'Settings',
            active: active == 'Settings',
            route: '/settings',
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final String route;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: active
          ? null
          : () {
              if (route == '/') {
                Navigator.popUntil(context, (route) => route.isFirst);
              } else {
                Navigator.pushReplacementNamed(context, route);
              }
            },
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

class _AddHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _AddHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              color: AppColors.primary,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF2F3F9),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Jadwal Baru',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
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

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.textSecondary),
    filled: true,
    fillColor: const Color(0xFFF2F3F9),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: AppColors.gradientPrimaryStart,
        width: 2,
      ),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );
}

class _DayPicker extends StatelessWidget {
  final Set<int> activeDays;
  final VoidCallback onChanged;

  const _DayPicker({required this.activeDays, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
    return _LabeledField(
      label: 'Hari Aktif',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(labels.length, (index) {
          final active = activeDays.contains(index);
          return GestureDetector(
            onTap: () {
              if (active) {
                activeDays.remove(index);
              } else {
                activeDays.add(index);
              }
              onChanged();
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: active
                    ? const LinearGradient(
                        colors: [
                          AppColors.gradientPrimaryStart,
                          AppColors.gradientPrimaryEnd,
                        ],
                      )
                    : null,
                color: active ? null : const Color(0xFFF2F3F9),
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: active ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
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
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFECEEF3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Nama & Catatan Kegiatan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (widget.canRemove)
                IconButton(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.close, size: 20),
                  color: AppColors.textSecondary,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: widget.controller.title,
            decoration: _inputDecoration('Misal: Olahraga Ringan'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: widget.controller.note,
            minLines: 2,
            maxLines: 3,
            decoration: _inputDecoration('Catatan singkat kegiatan'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _PickerButton(
                  label: 'Jam Mulai',
                  value: widget.controller.time,
                  icon: Icons.schedule,
                  onTap: _pickTime,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: widget.controller.duration,
                  decoration: _inputDecoration('Durasi'),
                  items: const [
                    DropdownMenuItem(value: 15, child: Text('15 Menit')),
                    DropdownMenuItem(value: 30, child: Text('30 Menit')),
                    DropdownMenuItem(value: 60, child: Text('1 Jam')),
                  ],
                  onChanged: (value) =>
                      setState(() => widget.controller.duration = value ?? 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Ikon Kegiatan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _iconChoice(
                Icons.wb_sunny,
                AppColors.bgHealth,
                '#FEF3C7',
                'wb_sunny',
              ),
              _iconChoice(
                Icons.fitness_center,
                AppColors.bgFitness,
                '#DCFCE7',
                'fitness_center',
              ),
              _iconChoice(
                Icons.self_improvement,
                AppColors.bgSpiritual,
                '#EDE9FE',
                'self_improvement',
              ),
              _iconChoice(
                Icons.menu_book,
                AppColors.bgWork,
                '#DBEAFE',
                'menu_book',
              ),
              _iconChoice(Icons.add, const Color(0xFFF2F3F9), '#F2F3F9', 'add'),
            ],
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

  Widget _iconChoice(
    IconData icon,
    Color background,
    String colorHex,
    String name,
  ) {
    final selected = widget.controller.iconName == name;
    return GestureDetector(
      onTap: () => setState(() {
        widget.controller.iconName = name;
        widget.controller.colorHex = colorHex;
      }),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: selected
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Icon(
          icon,
          size: 20,
          color: selected ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _PickerButton({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: _inputDecoration(label),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              value,
              style: const TextStyle(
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

class _SaveButton extends StatelessWidget {
  final bool isSaving;
  final VoidCallback? onTap;

  const _SaveButton({required this.isSaving, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.gradientPrimaryStart,
            AppColors.gradientPrimaryEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(50),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.check_circle_outline),
        label: Text(isSaving ? 'Menyimpan...' : 'Simpan Jadwal & Kegiatan'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
