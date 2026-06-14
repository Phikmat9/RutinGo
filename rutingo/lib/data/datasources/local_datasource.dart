import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../models/models.dart';
import '../../services/database_service.dart';

/// Local data source untuk SQLite operations
class LocalDataSource {
  final DatabaseService databaseService;

  LocalDataSource(this.databaseService);

  Future<Database> get _db => databaseService.database;

  // ============== SCHEDULE OPERATIONS ==============

  Future<int> createSchedule(ScheduleModel schedule) async {
    final db = await _db;
    return await db.insert(AppConstants.tableSchedules, schedule.toMap());
  }

  Future<List<ScheduleModel>> getAllSchedules() async {
    final db = await _db;
    final result = await db.query(AppConstants.tableSchedules);
    return result.map((map) => ScheduleModel.fromMap(map)).toList();
  }

  Future<ScheduleModel?> getScheduleById(int id) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableSchedules,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty ? ScheduleModel.fromMap(result.first) : null;
  }

  Future<bool> updateSchedule(ScheduleModel schedule) async {
    final db = await _db;
    final count = await db.update(
      AppConstants.tableSchedules,
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
    return count > 0;
  }

  Future<bool> deleteSchedule(int id) async {
    final db = await _db;
    final count = await db.delete(
      AppConstants.tableSchedules,
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Future<List<ScheduleModel>> getActiveSchedules() async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableSchedules,
      where: 'is_active = 1',
    );
    return result.map((map) => ScheduleModel.fromMap(map)).toList();
  }

  Future<bool> toggleScheduleActive(int id, bool isActive) async {
    final db = await _db;
    final count = await db.update(
      AppConstants.tableSchedules,
      {
        'is_active': isActive ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  // ============== SCHEDULE ITEM OPERATIONS ==============

  Future<int> addScheduleItem(ScheduleItemModel item) async {
    final db = await _db;
    return await db.insert(AppConstants.tableScheduleItems, item.toMap());
  }

  Future<List<ScheduleItemModel>> getItemsBySchedule(int scheduleId) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableScheduleItems,
      where: 'schedule_id = ?',
      whereArgs: [scheduleId],
      orderBy: 'sort_order ASC, start_time ASC',
    );
    return result.map((map) => ScheduleItemModel.fromMap(map)).toList();
  }

  Future<ScheduleItemModel?> getItemById(int id) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableScheduleItems,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty ? ScheduleItemModel.fromMap(result.first) : null;
  }

  Future<bool> updateScheduleItem(ScheduleItemModel item) async {
    final db = await _db;
    final count = await db.update(
      AppConstants.tableScheduleItems,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    return count > 0;
  }

  Future<bool> deleteScheduleItem(int id) async {
    final db = await _db;
    final count = await db.delete(
      AppConstants.tableScheduleItems,
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Future<int> getItemsCountBySchedule(int scheduleId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppConstants.tableScheduleItems} WHERE schedule_id = ?',
      [scheduleId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ============== ACTIVITY LOG OPERATIONS ==============

  Future<int> logActivity(ActivityLogModel log) async {
    final db = await _db;
    final existing = await db.query(
      AppConstants.tableActivityLogs,
      where: 'schedule_item_id = ? AND log_date = ?',
      whereArgs: [log.scheduleItemId, log.logDate],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final id = existing.first['id'] as int;
      await db.update(
        AppConstants.tableActivityLogs,
        log.copyWith(id: id).toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
      return id;
    }

    return await db.insert(AppConstants.tableActivityLogs, log.toMap());
  }

  Future<List<ActivityLogModel>> getLogsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _db;
    final startStr = start.toString().split(' ')[0];
    final endStr = end.toString().split(' ')[0];

    final result = await db.query(
      AppConstants.tableActivityLogs,
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: [startStr, endStr],
      orderBy: 'log_date DESC',
    );
    return result.map((map) => ActivityLogModel.fromMap(map)).toList();
  }

  Future<ActivityLogModel?> getLogByItemAndDate(int itemId, String date) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableActivityLogs,
      where: 'schedule_item_id = ? AND log_date = ?',
      whereArgs: [itemId, date],
    );
    return result.isNotEmpty ? ActivityLogModel.fromMap(result.first) : null;
  }

  Future<List<ActivityLogModel>> getLogsByDate(String date) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableActivityLogs,
      where: 'log_date = ?',
      whereArgs: [date],
    );
    return result.map((map) => ActivityLogModel.fromMap(map)).toList();
  }

  Future<int> getCompletedCountByDate(String date) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppConstants.tableActivityLogs} WHERE log_date = ? AND status = ?',
      [date, AppConstants.statusDone],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTotalCountByDate(String date) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(DISTINCT schedule_item_id) as count FROM ${AppConstants.tableActivityLogs} WHERE log_date = ?',
      [date],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<bool> updateActivityLog(ActivityLogModel log) async {
    final db = await _db;
    final count = await db.update(
      AppConstants.tableActivityLogs,
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
    return count > 0;
  }

  // ============== NOTE OPERATIONS ==============

  Future<int> saveNote(NoteModel note) async {
    final db = await _db;
    return await db.insert(
      AppConstants.tableNotes,
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<NoteModel?> getNoteByItemId(int itemId) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableNotes,
      where: 'schedule_item_id = ?',
      whereArgs: [itemId],
    );
    return result.isNotEmpty ? NoteModel.fromMap(result.first) : null;
  }

  Future<bool> deleteNote(int id) async {
    final db = await _db;
    final count = await db.delete(
      AppConstants.tableNotes,
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }

  Future<bool> deleteNoteByItemId(int itemId) async {
    final db = await _db;
    final count = await db.delete(
      AppConstants.tableNotes,
      where: 'schedule_item_id = ?',
      whereArgs: [itemId],
    );
    return count > 0;
  }

  // ============== TEMPLATE OPERATIONS ==============

  Future<List<ScheduleTemplateModel>> getAllTemplates() async {
    final db = await _db;
    final result = await db.query(AppConstants.tableScheduleTemplates);
    return result.map((map) => ScheduleTemplateModel.fromMap(map)).toList();
  }

  Future<ScheduleTemplateModel?> getTemplateById(int id) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableScheduleTemplates,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty
        ? ScheduleTemplateModel.fromMap(result.first)
        : null;
  }

  Future<List<ScheduleTemplateModel>> getTemplatesByCategory(
    String category,
  ) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableScheduleTemplates,
      where: 'category = ?',
      whereArgs: [category],
    );
    return result.map((map) => ScheduleTemplateModel.fromMap(map)).toList();
  }

  Future<int> saveTemplate(ScheduleTemplateModel template) async {
    final db = await _db;
    return await db.insert(
      AppConstants.tableScheduleTemplates,
      template.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Import template sebagai schedule baru dan kembalikan schedule ID
  Future<int> importTemplateAsSchedule(
    int templateId,
    String scheduleName,
  ) async {
    final db = await _db;
    final template = await getTemplateById(templateId);
    if (template == null) return -1;

    final now = DateTime.now().toIso8601String();
    final scheduleMap = {
      'template_id': templateId,
      'name': scheduleName,
      'description': template.description,
      'is_active': 1,
      'active_days': null,
      'created_at': now,
      'updated_at': now,
    };
    final scheduleId = await db.insert(
      AppConstants.tableSchedules,
      scheduleMap,
    );

    // Parse items_json dan masukkan schedule_items
    try {
      final decoded = jsonDecode(template.itemsJson) as Map<String, dynamic>;
      final items = decoded['items'] as List<dynamic>?;
      if (items != null) {
        for (var item in items) {
          final itemMap = {
            'schedule_id': scheduleId,
            'title': item['title'] ?? '',
            'description': item['description'],
            'start_time': item['start_time'] ?? '00:00',
            'duration_minutes': item['duration_minutes'] ?? 30,
            'icon_name': item['icon_name'],
            'color_hex': item['color_hex'],
            'alarm_enabled': 1,
            'reminder_minutes': 10,
            'sort_order': 0,
            'created_at': now,
          };
          await db.insert(AppConstants.tableScheduleItems, itemMap);
        }
      }
    } catch (_) {
      // ignore json parse errors
    }

    return scheduleId;
  }

  // ============== SETTINGS OPERATIONS ==============

  Future<String?> getSetting(String key) async {
    final db = await _db;
    final result = await db.query(
      AppConstants.tableUserSettings,
      where: 'key = ?',
      whereArgs: [key],
    );
    return result.isNotEmpty ? result.first['value'] as String? : null;
  }

  Future<bool> setSetting(String key, String value) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    await db.insert(AppConstants.tableUserSettings, {
      'key': key,
      'value': value,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return true;
  }
}
