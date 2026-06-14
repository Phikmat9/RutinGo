import 'package:get_it/get_it.dart';
import 'services/database_service.dart';
import 'data/datasources/local_datasource.dart';
import 'data/repositories/repository_impl.dart';
import 'domain/repositories/repositories.dart';
import 'domain/usecases/usecases.dart';
import 'presentation/today/today_cubit.dart';
import 'presentation/schedule/schedule_cubit.dart';

final getIt = GetIt.instance;

/// Setup Dependency Injection
Future<void> setupServiceLocator() async {
  // ============== SERVICES ==============
  getIt.registerSingleton<DatabaseService>(DatabaseService());

  // ============== DATA SOURCES ==============
  getIt.registerSingleton<LocalDataSource>(
    LocalDataSource(getIt<DatabaseService>()),
  );

  // ============== REPOSITORIES ==============
  getIt.registerSingleton<IScheduleRepository>(
    ScheduleRepositoryImpl(getIt<LocalDataSource>()),
  );

  getIt.registerSingleton<IScheduleItemRepository>(
    ScheduleItemRepositoryImpl(getIt<LocalDataSource>()),
  );

  getIt.registerSingleton<IActivityLogRepository>(
    ActivityLogRepositoryImpl(
      getIt<LocalDataSource>(),
      getIt<IScheduleItemRepository>(),
    ),
  );

  getIt.registerSingleton<INoteRepository>(
    NoteRepositoryImpl(getIt<LocalDataSource>()),
  );

  getIt.registerSingleton<ITemplateRepository>(
    TemplateRepositoryImpl(
      getIt<LocalDataSource>(),
      getIt<IScheduleRepository>(),
      getIt<IScheduleItemRepository>(),
    ),
  );

  getIt.registerSingleton<ISettingsRepository>(
    SettingsRepositoryImpl(getIt<LocalDataSource>()),
  );

  // ============== USE CASES ==============
  getIt.registerSingleton<CreateScheduleUseCase>(
    CreateScheduleUseCase(getIt<IScheduleRepository>()),
  );

  getIt.registerSingleton<GetAllSchedulesUseCase>(
    GetAllSchedulesUseCase(getIt<IScheduleRepository>()),
  );

  getIt.registerSingleton<GetTodayItemsUseCase>(
    GetTodayItemsUseCase(getIt<IScheduleItemRepository>()),
  );

  getIt.registerSingleton<AddScheduleItemUseCase>(
    AddScheduleItemUseCase(getIt<IScheduleItemRepository>()),
  );

  getIt.registerSingleton<MarkItemDoneUseCase>(
    MarkItemDoneUseCase(getIt<IActivityLogRepository>()),
  );

  getIt.registerSingleton<GetActivityLogByItemAndDateUseCase>(
    GetActivityLogByItemAndDateUseCase(getIt<IActivityLogRepository>()),
  );

  getIt.registerSingleton<GetProgressUseCase>(
    GetProgressUseCase(getIt<IActivityLogRepository>()),
  );

  getIt.registerSingleton<GetStreakUseCase>(
    GetStreakUseCase(getIt<IActivityLogRepository>()),
  );

  getIt.registerSingleton<SaveNoteUseCase>(
    SaveNoteUseCase(getIt<INoteRepository>()),
  );

  getIt.registerSingleton<GetNoteUseCase>(
    GetNoteUseCase(getIt<INoteRepository>()),
  );

  getIt.registerSingleton<GetAllTemplatesUseCase>(
    GetAllTemplatesUseCase(getIt<ITemplateRepository>()),
  );

  getIt.registerSingleton<DeleteScheduleItemUseCase>(
    DeleteScheduleItemUseCase(getIt<IScheduleItemRepository>()),
  );

  getIt.registerSingleton<DeleteScheduleUseCase>(
    DeleteScheduleUseCase(getIt<IScheduleRepository>()),
  );

  getIt.registerSingleton<UpdateScheduleUseCase>(
    UpdateScheduleUseCase(getIt<IScheduleRepository>()),
  );

  getIt.registerSingleton<GetActivityLogsUseCase>(
    GetActivityLogsUseCase(getIt<IActivityLogRepository>()),
  );

  // ============== PRESENTATION / CUBITS ==============
  getIt.registerFactory(
    () => TodayCubit(
      getIt<GetTodayItemsUseCase>(),
      getIt<GetStreakUseCase>(),
      getIt<GetActivityLogByItemAndDateUseCase>(),
      getIt<MarkItemDoneUseCase>(),
    ),
  );

  getIt.registerFactory(
    () => ScheduleCubit(
      getIt<GetAllSchedulesUseCase>(),
      getIt<CreateScheduleUseCase>(),
      getIt<AddScheduleItemUseCase>(),
    ),
  );
}
