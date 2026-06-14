import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/usecases.dart';
import 'schedule_state.dart';
import '../../domain/entities/entities.dart';

class ScheduleCubit extends Cubit<ScheduleState> {
  final GetAllSchedulesUseCase getAll;
  final CreateScheduleUseCase create;
  final AddScheduleItemUseCase addItem;

  ScheduleCubit(this.getAll, this.create, this.addItem)
    : super(const ScheduleState());

  Future<void> loadSchedules() async {
    emit(state.copyWith(status: ScheduleStatus.loading));
    try {
      final list = await getAll.call();
      emit(state.copyWith(status: ScheduleStatus.loaded, schedules: list));
    } catch (e) {
      emit(state.copyWith(status: ScheduleStatus.error, error: e.toString()));
    }
  }

  Future<int> addSchedule(
    String name, {
    String? description,
    List<int>? activeDays,
    List<ScheduleItemDraft> items = const [],
  }) async {
    final schedule = ScheduleEntity(
      id: null,
      name: name,
      description: description,
      isActive: true,
      activeDays: activeDays,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      templateId: null,
    );
    final id = await create.call(schedule);
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.title.trim().isEmpty) continue;
      await addItem.call(
        ScheduleItemEntity(
          scheduleId: id,
          title: item.title.trim(),
          description: item.description?.trim().isEmpty ?? true
              ? null
              : item.description!.trim(),
          startTime: item.startTime,
          durationMinutes: item.durationMinutes,
          iconName: item.iconName,
          colorHex: item.colorHex,
          sortOrder: i,
          createdAt: DateTime.now(),
        ),
      );
    }
    await loadSchedules();
    return id;
  }
}

class ScheduleItemDraft {
  final String title;
  final String? description;
  final String startTime;
  final int durationMinutes;
  final String iconName;
  final String colorHex;

  const ScheduleItemDraft({
    required this.title,
    this.description,
    required this.startTime,
    required this.durationMinutes,
    required this.iconName,
    required this.colorHex,
  });
}
