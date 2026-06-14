import '../entities/entities.dart';

/// Repository interface untuk Schedule
abstract class IScheduleRepository {
  Future<int> createSchedule(ScheduleEntity schedule);
  Future<List<ScheduleEntity>> getAllSchedules();
  Future<ScheduleEntity?> getScheduleById(int id);
  Future<bool> updateSchedule(ScheduleEntity schedule);
  Future<bool> deleteSchedule(int id);
  Future<List<ScheduleEntity>> getActiveSchedules();
  Future<bool> toggleScheduleActive(int id, bool isActive);
}

/// Repository interface untuk Schedule Item
abstract class IScheduleItemRepository {
  Future<int> addScheduleItem(ScheduleItemEntity item);
  Future<List<ScheduleItemEntity>> getItemsBySchedule(int scheduleId);
  Future<ScheduleItemEntity?> getItemById(int id);
  Future<bool> updateScheduleItem(ScheduleItemEntity item);
  Future<bool> deleteScheduleItem(int id);
  Future<List<ScheduleItemEntity>> getTodayItems();
  Future<int> getItemsCountBySchedule(int scheduleId);
}

/// Repository interface untuk Activity Log
abstract class IActivityLogRepository {
  Future<int> logActivity(ActivityLogEntity log);
  Future<List<ActivityLogEntity>> getLogsByDateRange(DateTime start, DateTime end);
  Future<ActivityLogEntity?> getLogByItemAndDate(int itemId, String date);
  Future<List<ActivityLogEntity>> getLogsByDate(String date);
  Future<int> getCompletedCountByDate(String date);
  Future<int> getTotalCountByDate(String date);
  Future<int> getStreakCount();
  Future<ProgressStatsEntity> getProgressStats(DateTime start, DateTime end);
  Future<bool> updateActivityLog(ActivityLogEntity log);
}

/// Repository interface untuk Note
abstract class INoteRepository {
  Future<int> saveNote(NoteEntity note);
  Future<NoteEntity?> getNoteByItemId(int itemId);
  Future<bool> deleteNote(int id);
  Future<bool> deleteNoteByItemId(int itemId);
}

/// Repository interface untuk Schedule Template
abstract class ITemplateRepository {
  Future<List<ScheduleTemplateEntity>> getAllTemplates();
  Future<ScheduleTemplateEntity?> getTemplateById(int id);
  Future<int> saveAsTemplate(String name, String? description, String? category, String itemsJson);
  Future<int> importTemplate(int templateId, String scheduleName);
  Future<List<ScheduleTemplateEntity>> getTemplatesByCategory(String category);
}

/// Repository interface untuk User Settings
abstract class ISettingsRepository {
  Future<String?> getSetting(String key);
  Future<bool> setSetting(String key, String value);
  Future<int?> getSettingAsInt(String key);
  Future<bool> setSettingAsInt(String key, int value);
  Future<bool> getSettingAsBoolean(String key);
  Future<bool> setSettingAsBoolean(String key, bool value);
}
