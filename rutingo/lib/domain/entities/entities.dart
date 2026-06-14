import 'package:equatable/equatable.dart';

/// Entity untuk Schedule (Jadwal)
class ScheduleEntity extends Equatable {
  final int? id;
  final int? templateId;
  final String name;
  final String? description;
  final bool isActive;
  final List<int>? activeDays; // 0-6 = Mon-Sun
  final DateTime createdAt;
  final DateTime updatedAt;

  const ScheduleEntity({
    this.id,
    this.templateId,
    required this.name,
    this.description,
    required this.isActive,
    this.activeDays,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, templateId, name, description, isActive, activeDays, createdAt, updatedAt];
}

/// Entity untuk Schedule Item (Kegiatan dalam Jadwal)
class ScheduleItemEntity extends Equatable {
  final int? id;
  final int scheduleId;
  final String title;
  final String? description;
  final String startTime; // HH:mm
  final int durationMinutes;
  final String? iconName;
  final String? colorHex;
  final bool alarmEnabled;
  final int reminderMinutes;
  final int sortOrder;
  final DateTime createdAt;

  const ScheduleItemEntity({
    this.id,
    required this.scheduleId,
    required this.title,
    this.description,
    required this.startTime,
    this.durationMinutes = 30,
    this.iconName,
    this.colorHex,
    this.alarmEnabled = true,
    this.reminderMinutes = 10,
    this.sortOrder = 0,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    scheduleId,
    title,
    description,
    startTime,
    durationMinutes,
    iconName,
    colorHex,
    alarmEnabled,
    reminderMinutes,
    sortOrder,
    createdAt,
  ];
}

/// Entity untuk Activity Log (Riwayat aktivitas)
class ActivityLogEntity extends Equatable {
  final int? id;
  final int scheduleItemId;
  final String logDate; // YYYY-MM-DD
  final String status; // done, skipped, missed
  final DateTime? completedAt;
  final DateTime createdAt;

  const ActivityLogEntity({
    this.id,
    required this.scheduleItemId,
    required this.logDate,
    required this.status,
    this.completedAt,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, scheduleItemId, logDate, status, completedAt, createdAt];
}

/// Entity untuk Note (Catatan per kegiatan)
class NoteEntity extends Equatable {
  final int? id;
  final int scheduleItemId;
  final String content;
  final DateTime updatedAt;

  const NoteEntity({
    this.id,
    required this.scheduleItemId,
    required this.content,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, scheduleItemId, content, updatedAt];
}

/// Entity untuk Schedule Template
class ScheduleTemplateEntity extends Equatable {
  final int? id;
  final String name;
  final String? description;
  final String? category;
  final String? thumbnailIcon;
  final String itemsJson;
  final bool isBuiltin;
  final DateTime createdAt;

  const ScheduleTemplateEntity({
    this.id,
    required this.name,
    this.description,
    this.category,
    this.thumbnailIcon,
    required this.itemsJson,
    this.isBuiltin = false,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, description, category, thumbnailIcon, itemsJson, isBuiltin, createdAt];
}

/// Entity untuk Progress Statistics
class ProgressStatsEntity extends Equatable {
  final int totalDays;
  final int completedDays;
  final double averageCompletion;
  final int currentStreak;
  final int bestStreak;
  final int totalActivities;
  final int totalCompleted;

  const ProgressStatsEntity({
    required this.totalDays,
    required this.completedDays,
    required this.averageCompletion,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalActivities,
    required this.totalCompleted,
  });

  @override
  List<Object> get props => [totalDays, completedDays, averageCompletion, currentStreak, bestStreak, totalActivities, totalCompleted];
}
