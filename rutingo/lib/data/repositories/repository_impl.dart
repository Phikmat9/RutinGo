import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../../core/constants/app_constants.dart';
import '../models/models.dart';
import '../datasources/local_datasource.dart';

/// Implementasi Schedule Repository
class ScheduleRepositoryImpl implements IScheduleRepository {
  final LocalDataSource localDataSource;

  ScheduleRepositoryImpl(this.localDataSource);

  @override
  Future<int> createSchedule(ScheduleEntity schedule) async {
    final model = ScheduleModel(
      name: schedule.name,
      description: schedule.description,
      isActive: schedule.isActive,
      activeDays: schedule.activeDays,
      createdAt: schedule.createdAt,
      updatedAt: schedule.updatedAt,
      templateId: schedule.templateId,
    );
    return await localDataSource.createSchedule(model);
  }

  @override
  Future<List<ScheduleEntity>> getAllSchedules() async {
    return await localDataSource.getAllSchedules();
  }

  @override
  Future<ScheduleEntity?> getScheduleById(int id) async {
    return await localDataSource.getScheduleById(id);
  }

  @override
  Future<bool> updateSchedule(ScheduleEntity schedule) async {
    if (schedule.id == null) return false;
    final model = ScheduleModel(
      id: schedule.id,
      name: schedule.name,
      description: schedule.description,
      isActive: schedule.isActive,
      activeDays: schedule.activeDays,
      createdAt: schedule.createdAt,
      updatedAt: DateTime.now(),
      templateId: schedule.templateId,
    );
    return await localDataSource.updateSchedule(model);
  }

  @override
  Future<bool> deleteSchedule(int id) async {
    return await localDataSource.deleteSchedule(id);
  }

  @override
  Future<List<ScheduleEntity>> getActiveSchedules() async {
    return await localDataSource.getActiveSchedules();
  }

  @override
  Future<bool> toggleScheduleActive(int id, bool isActive) async {
    return await localDataSource.toggleScheduleActive(id, isActive);
  }
}

/// Implementasi Schedule Item Repository
class ScheduleItemRepositoryImpl implements IScheduleItemRepository {
  final LocalDataSource localDataSource;

  ScheduleItemRepositoryImpl(this.localDataSource);

  @override
  Future<int> addScheduleItem(ScheduleItemEntity item) async {
    final model = ScheduleItemModel(
      scheduleId: item.scheduleId,
      title: item.title,
      description: item.description,
      startTime: item.startTime,
      durationMinutes: item.durationMinutes,
      iconName: item.iconName,
      colorHex: item.colorHex,
      alarmEnabled: item.alarmEnabled,
      reminderMinutes: item.reminderMinutes,
      sortOrder: item.sortOrder,
      createdAt: item.createdAt,
    );
    return await localDataSource.addScheduleItem(model);
  }

  @override
  Future<List<ScheduleItemEntity>> getItemsBySchedule(int scheduleId) async {
    return await localDataSource.getItemsBySchedule(scheduleId);
  }

  @override
  Future<ScheduleItemEntity?> getItemById(int id) async {
    return await localDataSource.getItemById(id);
  }

  @override
  Future<bool> updateScheduleItem(ScheduleItemEntity item) async {
    if (item.id == null) return false;
    final model = ScheduleItemModel(
      id: item.id,
      scheduleId: item.scheduleId,
      title: item.title,
      description: item.description,
      startTime: item.startTime,
      durationMinutes: item.durationMinutes,
      iconName: item.iconName,
      colorHex: item.colorHex,
      alarmEnabled: item.alarmEnabled,
      reminderMinutes: item.reminderMinutes,
      sortOrder: item.sortOrder,
      createdAt: item.createdAt,
    );
    return await localDataSource.updateScheduleItem(model);
  }

  @override
  Future<bool> deleteScheduleItem(int id) async {
    return await localDataSource.deleteScheduleItem(id);
  }

  @override
  Future<List<ScheduleItemEntity>> getTodayItems() async {
    final allSchedules = await localDataSource.getAllSchedules();
    final todayItems = <ScheduleItemEntity>[];
    final today = DateTime.now().weekday - 1; // 0 = Monday

    // Filter schedules yang aktif hari ini
    for (var schedule in allSchedules) {
      if (!schedule.isActive || schedule.id == null) continue;
      final activeDays = schedule.activeDays;
      if (activeDays == null ||
          activeDays.isEmpty ||
          activeDays.contains(today)) {
        final items = await localDataSource.getItemsBySchedule(schedule.id!);
        todayItems.addAll(items);
      }
    }

    // Sort berdasarkan start_time
    todayItems.sort((a, b) => a.startTime.compareTo(b.startTime));
    return todayItems;
  }

  @override
  Future<int> getItemsCountBySchedule(int scheduleId) async {
    return await localDataSource.getItemsCountBySchedule(scheduleId);
  }
}

/// Implementasi Activity Log Repository
class ActivityLogRepositoryImpl implements IActivityLogRepository {
  final LocalDataSource localDataSource;
  final IScheduleItemRepository itemRepository;

  ActivityLogRepositoryImpl(this.localDataSource, this.itemRepository);

  @override
  Future<int> logActivity(ActivityLogEntity log) async {
    final model = ActivityLogModel(
      scheduleItemId: log.scheduleItemId,
      logDate: log.logDate,
      status: log.status,
      completedAt: log.completedAt,
      createdAt: log.createdAt,
    );
    return await localDataSource.logActivity(model);
  }

  @override
  Future<List<ActivityLogEntity>> getLogsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    return await localDataSource.getLogsByDateRange(start, end);
  }

  @override
  Future<ActivityLogEntity?> getLogByItemAndDate(
    int itemId,
    String date,
  ) async {
    return await localDataSource.getLogByItemAndDate(itemId, date);
  }

  @override
  Future<List<ActivityLogEntity>> getLogsByDate(String date) async {
    return await localDataSource.getLogsByDate(date);
  }

  @override
  Future<int> getCompletedCountByDate(String date) async {
    return await localDataSource.getCompletedCountByDate(date);
  }

  @override
  Future<int> getTotalCountByDate(String date) async {
    return await localDataSource.getTotalCountByDate(date);
  }

  @override
  Future<int> getStreakCount() async {
    final today = DateTime.now();
    int streak = 0;
    int checkDay = 1;

    while (checkDay <= 365) {
      final checkDate = today.subtract(Duration(days: checkDay));
      final dateStr = checkDate.toString().split(' ')[0];

      final completed = await getCompletedCountByDate(dateStr);
      final total = await getTotalCountByDate(dateStr);

      if (total == 0 || completed != total) {
        break;
      }
      streak++;
      checkDay++;
    }

    return streak;
  }

  @override
  Future<ProgressStatsEntity> getProgressStats(
    DateTime start,
    DateTime end,
  ) async {
    final logs = await getLogsByDateRange(start, end);

    final daySet = <String>{};
    final completedDaySet = <String>{};
    final completedCount = logs
        .where((l) => l.status == AppConstants.statusDone)
        .length;
    final totalCount = logs.length;

    for (var log in logs) {
      daySet.add(log.logDate);
      if (log.status == AppConstants.statusDone) {
        completedDaySet.add(log.logDate);
      }
    }

    final totalDays = daySet.length;
    final completedDays = completedDaySet.length;
    final avgCompletion = totalDays > 0
        ? (completedCount / totalCount) * 100
        : 0.0;
    final currentStreak = await getStreakCount();

    // Get best streak from settings (ini nanti akan di-implement di SettingsRepository)
    final bestStreak = currentStreak; // placeholder

    return ProgressStatsEntity(
      totalDays: totalDays,
      completedDays: completedDays,
      averageCompletion: avgCompletion,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      totalActivities: totalCount,
      totalCompleted: completedCount,
    );
  }

  @override
  Future<bool> updateActivityLog(ActivityLogEntity log) async {
    if (log.id == null) return false;
    final model = ActivityLogModel(
      id: log.id,
      scheduleItemId: log.scheduleItemId,
      logDate: log.logDate,
      status: log.status,
      completedAt: log.completedAt,
      createdAt: log.createdAt,
    );
    return await localDataSource.updateActivityLog(model);
  }
}

/// Implementasi Note Repository
class NoteRepositoryImpl implements INoteRepository {
  final LocalDataSource localDataSource;

  NoteRepositoryImpl(this.localDataSource);

  @override
  Future<int> saveNote(NoteEntity note) async {
    final model = NoteModel(
      scheduleItemId: note.scheduleItemId,
      content: note.content,
      updatedAt: DateTime.now(),
    );
    return await localDataSource.saveNote(model);
  }

  @override
  Future<NoteEntity?> getNoteByItemId(int itemId) async {
    return await localDataSource.getNoteByItemId(itemId);
  }

  @override
  Future<bool> deleteNote(int id) async {
    return await localDataSource.deleteNote(id);
  }

  @override
  Future<bool> deleteNoteByItemId(int itemId) async {
    return await localDataSource.deleteNoteByItemId(itemId);
  }
}

/// Implementasi Template Repository
class TemplateRepositoryImpl implements ITemplateRepository {
  final LocalDataSource localDataSource;
  final IScheduleRepository scheduleRepository;
  final IScheduleItemRepository itemRepository;

  TemplateRepositoryImpl(
    this.localDataSource,
    this.scheduleRepository,
    this.itemRepository,
  );

  @override
  Future<List<ScheduleTemplateEntity>> getAllTemplates() async {
    return await localDataSource.getAllTemplates();
  }

  @override
  Future<ScheduleTemplateEntity?> getTemplateById(int id) async {
    return await localDataSource.getTemplateById(id);
  }

  @override
  Future<int> saveAsTemplate(
    String name,
    String? description,
    String? category,
    String itemsJson,
  ) async {
    final model = ScheduleTemplateModel(
      name: name,
      description: description,
      category: category,
      itemsJson: itemsJson,
      isBuiltin: false,
      createdAt: DateTime.now(),
    );
    // Simpan ke data source dan kembalikan template id
    return await localDataSource.saveTemplate(model);
  }

  @override
  Future<int> importTemplate(int templateId, String scheduleName) async {
    // Panggil data source untuk meng-import template menjadi schedule
    return await localDataSource.importTemplateAsSchedule(
      templateId,
      scheduleName,
    );
  }

  @override
  Future<List<ScheduleTemplateEntity>> getTemplatesByCategory(
    String category,
  ) async {
    return await localDataSource.getTemplatesByCategory(category);
  }
}

/// Implementasi Settings Repository
class SettingsRepositoryImpl implements ISettingsRepository {
  final LocalDataSource localDataSource;

  SettingsRepositoryImpl(this.localDataSource);

  @override
  Future<String?> getSetting(String key) async {
    return await localDataSource.getSetting(key);
  }

  @override
  Future<bool> setSetting(String key, String value) async {
    return await localDataSource.setSetting(key, value);
  }

  @override
  Future<int?> getSettingAsInt(String key) async {
    final value = await localDataSource.getSetting(key);
    return value != null ? int.tryParse(value) : null;
  }

  @override
  Future<bool> setSettingAsInt(String key, int value) async {
    return await localDataSource.setSetting(key, value.toString());
  }

  @override
  Future<bool> getSettingAsBoolean(String key) async {
    final value = await localDataSource.getSetting(key);
    return value == '1' || value == 'true';
  }

  @override
  Future<bool> setSettingAsBoolean(String key, bool value) async {
    return await localDataSource.setSetting(key, value ? '1' : '0');
  }
}
