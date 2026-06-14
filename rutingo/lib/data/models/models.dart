import 'dart:convert';
import '../../domain/entities/entities.dart';

/// Model untuk Schedule - representasi data dari database
class ScheduleModel extends ScheduleEntity {
  const ScheduleModel({
    int? id,
    int? templateId,
    required String name,
    String? description,
    required bool isActive,
    List<int>? activeDays,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
         id: id,
         templateId: templateId,
         name: name,
         description: description,
         isActive: isActive,
         activeDays: activeDays,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Convert dari Map (database row)
  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as int,
      templateId: map['template_id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      isActive: (map['is_active'] as int) == 1,
      activeDays: map['active_days'] != null
          ? List<int>.from(jsonDecode(map['active_days'] as String) as List)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Convert ke Map (untuk database insert/update)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'template_id': templateId,
      'name': name,
      'description': description,
      'is_active': isActive ? 1 : 0,
      'active_days': activeDays != null ? jsonEncode(activeDays) : null,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Copy with
  ScheduleModel copyWith({
    int? id,
    int? templateId,
    String? name,
    String? description,
    bool? isActive,
    List<int>? activeDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      activeDays: activeDays ?? this.activeDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Model untuk Schedule Item
class ScheduleItemModel extends ScheduleItemEntity {
  const ScheduleItemModel({
    int? id,
    required int scheduleId,
    required String title,
    String? description,
    required String startTime,
    int durationMinutes = 30,
    String? iconName,
    String? colorHex,
    bool alarmEnabled = true,
    int reminderMinutes = 10,
    int sortOrder = 0,
    required DateTime createdAt,
  }) : super(
         id: id,
         scheduleId: scheduleId,
         title: title,
         description: description,
         startTime: startTime,
         durationMinutes: durationMinutes,
         iconName: iconName,
         colorHex: colorHex,
         alarmEnabled: alarmEnabled,
         reminderMinutes: reminderMinutes,
         sortOrder: sortOrder,
         createdAt: createdAt,
       );

  factory ScheduleItemModel.fromMap(Map<String, dynamic> map) {
    return ScheduleItemModel(
      id: map['id'] as int,
      scheduleId: map['schedule_id'] as int,
      title: map['title'] as String,
      description: map['description'] as String?,
      startTime: map['start_time'] as String,
      durationMinutes: map['duration_minutes'] as int? ?? 30,
      iconName: map['icon_name'] as String?,
      colorHex: map['color_hex'] as String?,
      alarmEnabled: (map['alarm_enabled'] as int? ?? 1) == 1,
      reminderMinutes: map['reminder_minutes'] as int? ?? 10,
      sortOrder: map['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'schedule_id': scheduleId,
      'title': title,
      'description': description,
      'start_time': startTime,
      'duration_minutes': durationMinutes,
      'icon_name': iconName,
      'color_hex': colorHex,
      'alarm_enabled': alarmEnabled ? 1 : 0,
      'reminder_minutes': reminderMinutes,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ScheduleItemModel copyWith({
    int? id,
    int? scheduleId,
    String? title,
    String? description,
    String? startTime,
    int? durationMinutes,
    String? iconName,
    String? colorHex,
    bool? alarmEnabled,
    int? reminderMinutes,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return ScheduleItemModel(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      alarmEnabled: alarmEnabled ?? this.alarmEnabled,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Model untuk Activity Log
class ActivityLogModel extends ActivityLogEntity {
  const ActivityLogModel({
    int? id,
    required int scheduleItemId,
    required String logDate,
    required String status,
    DateTime? completedAt,
    required DateTime createdAt,
  }) : super(
         id: id,
         scheduleItemId: scheduleItemId,
         logDate: logDate,
         status: status,
         completedAt: completedAt,
         createdAt: createdAt,
       );

  factory ActivityLogModel.fromMap(Map<String, dynamic> map) {
    return ActivityLogModel(
      id: map['id'] as int,
      scheduleItemId: map['schedule_item_id'] as int,
      logDate: map['log_date'] as String,
      status: map['status'] as String,
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'schedule_item_id': scheduleItemId,
      'log_date': logDate,
      'status': status,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  ActivityLogModel copyWith({
    int? id,
    int? scheduleItemId,
    String? logDate,
    String? status,
    DateTime? completedAt,
    DateTime? createdAt,
  }) {
    return ActivityLogModel(
      id: id ?? this.id,
      scheduleItemId: scheduleItemId ?? this.scheduleItemId,
      logDate: logDate ?? this.logDate,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Model untuk Note
class NoteModel extends NoteEntity {
  const NoteModel({
    int? id,
    required int scheduleItemId,
    required String content,
    required DateTime updatedAt,
  }) : super(
         id: id,
         scheduleItemId: scheduleItemId,
         content: content,
         updatedAt: updatedAt,
       );

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as int,
      scheduleItemId: map['schedule_item_id'] as int,
      content: map['content'] as String,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'schedule_item_id': scheduleItemId,
      'content': content,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

/// Model untuk Schedule Template
class ScheduleTemplateModel extends ScheduleTemplateEntity {
  const ScheduleTemplateModel({
    int? id,
    required String name,
    String? description,
    String? category,
    String? thumbnailIcon,
    required String itemsJson,
    bool isBuiltin = false,
    required DateTime createdAt,
  }) : super(
         id: id,
         name: name,
         description: description,
         category: category,
         thumbnailIcon: thumbnailIcon,
         itemsJson: itemsJson,
         isBuiltin: isBuiltin,
         createdAt: createdAt,
       );

  factory ScheduleTemplateModel.fromMap(Map<String, dynamic> map) {
    return ScheduleTemplateModel(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      thumbnailIcon: map['thumbnail_icon'] as String?,
      itemsJson: map['items_json'] as String,
      isBuiltin: (map['is_builtin'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'thumbnail_icon': thumbnailIcon,
      'items_json': itemsJson,
      'is_builtin': isBuiltin ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
