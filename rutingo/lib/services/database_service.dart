import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import '../core/constants/app_constants.dart';

/// Service untuk mengelola database SQLite aplikasi RutinGo
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;
  static bool _isDesktopFactoryInitialized = false;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    _initDesktopDatabaseFactory();
    String path = join(await getDatabasesPath(), AppConstants.dbName);
    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  void _initDesktopDatabaseFactory() {
    if (kIsWeb || _isDesktopFactoryInitialized) return;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _isDesktopFactoryInitialized = true;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // Migration logic here
    }
  }

  Future<void> _createTables(Database db) async {
    // Create schedules table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableSchedules} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        template_id INTEGER,
        name TEXT NOT NULL,
        description TEXT,
        is_active INTEGER DEFAULT 1,
        active_days TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create schedule_items table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableScheduleItems} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        schedule_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        start_time TEXT NOT NULL,
        duration_minutes INTEGER DEFAULT 30,
        icon_name TEXT,
        color_hex TEXT,
        alarm_enabled INTEGER DEFAULT 1,
        reminder_minutes INTEGER DEFAULT 10,
        sort_order INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (schedule_id) REFERENCES ${AppConstants.tableSchedules}(id) ON DELETE CASCADE
      )
    ''');

    // Create index pada schedule_id
    await db.execute('''
      CREATE INDEX idx_schedule_items_schedule_id 
      ON ${AppConstants.tableScheduleItems}(schedule_id)
    ''');

    // Create notes table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableNotes} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        schedule_item_id INTEGER NOT NULL UNIQUE,
        content TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (schedule_item_id) REFERENCES ${AppConstants.tableScheduleItems}(id) ON DELETE CASCADE
      )
    ''');

    // Create activity_logs table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableActivityLogs} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        schedule_item_id INTEGER NOT NULL,
        log_date TEXT NOT NULL,
        status TEXT NOT NULL,
        completed_at TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (schedule_item_id) REFERENCES ${AppConstants.tableScheduleItems}(id) ON DELETE CASCADE
      )
    ''');

    // Create index pada log_date dan schedule_item_id
    await db.execute('''
      CREATE INDEX idx_activity_logs_date 
      ON ${AppConstants.tableActivityLogs}(log_date)
    ''');

    await db.execute('''
      CREATE INDEX idx_activity_logs_item 
      ON ${AppConstants.tableActivityLogs}(schedule_item_id)
    ''');

    // Create schedule_templates table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableScheduleTemplates} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        category TEXT,
        thumbnail_icon TEXT,
        items_json TEXT NOT NULL,
        is_builtin INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // Create user_settings table
    await db.execute('''
      CREATE TABLE ${AppConstants.tableUserSettings} (
        key TEXT PRIMARY KEY,
        value TEXT,
        updated_at TEXT
      )
    ''');

    // Insert default built-in templates
    await _insertDefaultTemplates(db);
    // Insert default settings
    await _insertDefaultSettings(db);
  }

  Future<void> _insertDefaultTemplates(Database db) async {
    const String morningRitualsTemplate = '''
    {
      "template_name": "Rutinitas Pagi Muslim",
      "category": "ibadah",
      "items": [
        {"title": "Bangun Pagi", "start_time": "04:00", "duration_minutes": 15, "icon_name": "alarm", "color_hex": "#1A73E8"},
        {"title": "Shalat Subuh", "start_time": "04:30", "duration_minutes": 20, "icon_name": "mosque", "color_hex": "#34A853"},
        {"title": "Dzikir Pagi", "start_time": "05:00", "duration_minutes": 15, "icon_name": "auto_stories", "color_hex": "#34A853"},
        {"title": "Olahraga Ringan", "start_time": "05:30", "duration_minutes": 30, "icon_name": "fitness_center", "color_hex": "#FBBC04"},
        {"title": "Mandi & Persiapan", "start_time": "06:15", "duration_minutes": 30, "icon_name": "shower", "color_hex": "#1A73E8"},
        {"title": "Sarapan", "start_time": "07:00", "duration_minutes": 30, "icon_name": "restaurant", "color_hex": "#FBBC04"}
      ]
    }
    ''';

    const String workoutTemplate = '''
    {
      "template_name": "Workout Pagi",
      "category": "olahraga",
      "items": [
        {"title": "Pemanasan", "start_time": "06:00", "duration_minutes": 10, "icon_name": "fitness_center", "color_hex": "#1A73E8"},
        {"title": "Cardio", "start_time": "06:15", "duration_minutes": 20, "icon_name": "directions_run", "color_hex": "#FBBC04"},
        {"title": "Kekuatan Otot", "start_time": "06:40", "duration_minutes": 25, "icon_name": "fitness_center", "color_hex": "#EA4335"},
        {"title": "Pendinginan & Stretching", "start_time": "07:10", "duration_minutes": 10, "icon_name": "self_improvement", "color_hex": "#34A853"}
      ]
    }
    ''';

    const String productivityTemplate = '''
    {
      "template_name": "Produktivitas Kerja",
      "category": "produktivitas",
      "items": [
        {"title": "Perencanaan Harian", "start_time": "08:00", "duration_minutes": 15, "icon_name": "event_note", "color_hex": "#1A73E8"},
        {"title": "Fokus Kerja 1", "start_time": "08:20", "duration_minutes": 90, "icon_name": "work", "color_hex": "#4B5A9C"},
        {"title": "Istirahat Pendek", "start_time": "09:55", "duration_minutes": 10, "icon_name": "coffee", "color_hex": "#FBBC04"},
        {"title": "Fokus Kerja 2", "start_time": "10:10", "duration_minutes": 90, "icon_name": "work", "color_hex": "#4B5A9C"},
        {"title": "Shalat Dhuha & Istirahat", "start_time": "11:45", "duration_minutes": 30, "icon_name": "mosque", "color_hex": "#34A853"},
        {"title": "Review & Planning", "start_time": "12:20", "duration_minutes": 20, "icon_name": "fact_check", "color_hex": "#1A73E8"}
      ]
    }
    ''';

    final now = DateTime.now().toIso8601String();

    await db.insert(AppConstants.tableScheduleTemplates, {
      'name': 'Rutinitas Pagi Muslim',
      'category': 'ibadah',
      'thumbnail_icon': 'mosque',
      'items_json': morningRitualsTemplate,
      'is_builtin': 1,
      'created_at': now,
    });

    await db.insert(AppConstants.tableScheduleTemplates, {
      'name': 'Workout Pagi',
      'category': 'olahraga',
      'thumbnail_icon': 'fitness_center',
      'items_json': workoutTemplate,
      'is_builtin': 1,
      'created_at': now,
    });

    await db.insert(AppConstants.tableScheduleTemplates, {
      'name': 'Produktivitas Kerja',
      'category': 'produktivitas',
      'thumbnail_icon': 'work',
      'items_json': productivityTemplate,
      'is_builtin': 1,
      'created_at': now,
    });
  }

  Future<void> _insertDefaultSettings(Database db) async {
    final now = DateTime.now().toIso8601String();
    final defaultSettings = [
      {'key': AppConstants.prefTheme, 'value': 'system', 'updated_at': now},
      {'key': AppConstants.prefNotificationSound, 'value': '1', 'updated_at': now},
      {'key': AppConstants.prefNotificationReminder, 'value': '1', 'updated_at': now},
      {'key': AppConstants.prefMotivationalNotif, 'value': '1', 'updated_at': now},
      {'key': AppConstants.prefStreakCount, 'value': '0', 'updated_at': now},
      {'key': AppConstants.prefBestStreak, 'value': '0', 'updated_at': now},
    ];

    for (var setting in defaultSettings) {
      await db.insert(AppConstants.tableUserSettings, setting,
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
