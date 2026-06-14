import '../entities/entities.dart';
import '../repositories/repositories.dart';

// ============== USE CASES ==============

/// Use case untuk membuat jadwal baru
class CreateScheduleUseCase {
  final IScheduleRepository repository;

  CreateScheduleUseCase(this.repository);

  Future<int> call(ScheduleEntity schedule) async {
    return await repository.createSchedule(schedule);
  }
}

/// Use case untuk mendapatkan semua jadwal
class GetAllSchedulesUseCase {
  final IScheduleRepository repository;

  GetAllSchedulesUseCase(this.repository);

  Future<List<ScheduleEntity>> call() async {
    return await repository.getAllSchedules();
  }
}

/// Use case untuk mendapatkan item kegiatan hari ini
class GetTodayItemsUseCase {
  final IScheduleItemRepository repository;

  GetTodayItemsUseCase(this.repository);

  Future<List<ScheduleItemEntity>> call() async {
    return await repository.getTodayItems();
  }
}

/// Use case untuk menambah item kegiatan
class AddScheduleItemUseCase {
  final IScheduleItemRepository repository;

  AddScheduleItemUseCase(this.repository);

  Future<int> call(ScheduleItemEntity item) async {
    return await repository.addScheduleItem(item);
  }
}

/// Use case untuk menandai item selesai
class MarkItemDoneUseCase {
  final IActivityLogRepository repository;

  MarkItemDoneUseCase(this.repository);

  Future<int> call(int itemId, String date, {String status = 'done'}) async {
    final log = ActivityLogEntity(
      scheduleItemId: itemId,
      logDate: date,
      status: status,
      completedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
    return await repository.logActivity(log);
  }
}

/// Use case untuk mendapatkan log aktivitas berdasarkan item dan tanggal
class GetActivityLogByItemAndDateUseCase {
  final IActivityLogRepository repository;

  GetActivityLogByItemAndDateUseCase(this.repository);

  Future<ActivityLogEntity?> call(int itemId, String date) async {
    return await repository.getLogByItemAndDate(itemId, date);
  }
}

/// Use case untuk mendapatkan progress stats
class GetProgressUseCase {
  final IActivityLogRepository repository;

  GetProgressUseCase(this.repository);

  Future<ProgressStatsEntity> call(DateTime start, DateTime end) async {
    return await repository.getProgressStats(start, end);
  }
}

/// Use case untuk mendapatkan streak count
class GetStreakUseCase {
  final IActivityLogRepository repository;

  GetStreakUseCase(this.repository);

  Future<int> call() async {
    return await repository.getStreakCount();
  }
}

/// Use case untuk menyimpan catatan
class SaveNoteUseCase {
  final INoteRepository repository;

  SaveNoteUseCase(this.repository);

  Future<int> call(int itemId, String content) async {
    final note = NoteEntity(
      scheduleItemId: itemId,
      content: content,
      updatedAt: DateTime.now(),
    );
    return await repository.saveNote(note);
  }
}

/// Use case untuk mendapatkan catatan
class GetNoteUseCase {
  final INoteRepository repository;

  GetNoteUseCase(this.repository);

  Future<NoteEntity?> call(int itemId) async {
    return await repository.getNoteByItemId(itemId);
  }
}

/// Use case untuk mendapatkan semua template
class GetAllTemplatesUseCase {
  final ITemplateRepository repository;

  GetAllTemplatesUseCase(this.repository);

  Future<List<ScheduleTemplateEntity>> call() async {
    return await repository.getAllTemplates();
  }
}

/// Use case untuk menghapus item kegiatan
class DeleteScheduleItemUseCase {
  final IScheduleItemRepository repository;

  DeleteScheduleItemUseCase(this.repository);

  Future<bool> call(int id) async {
    return await repository.deleteScheduleItem(id);
  }
}

/// Use case untuk menghapus jadwal
class DeleteScheduleUseCase {
  final IScheduleRepository repository;

  DeleteScheduleUseCase(this.repository);

  Future<bool> call(int id) async {
    return await repository.deleteSchedule(id);
  }
}

/// Use case untuk mengupdate jadwal
class UpdateScheduleUseCase {
  final IScheduleRepository repository;

  UpdateScheduleUseCase(this.repository);

  Future<bool> call(ScheduleEntity schedule) async {
    return await repository.updateSchedule(schedule);
  }
}

/// Use case untuk mendapatkan activity logs
class GetActivityLogsUseCase {
  final IActivityLogRepository repository;

  GetActivityLogsUseCase(this.repository);

  Future<List<ActivityLogEntity>> call(DateTime start, DateTime end) async {
    return await repository.getLogsByDateRange(start, end);
  }
}
