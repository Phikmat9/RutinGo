import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/usecases/usecases.dart';
import 'today_state.dart';

class TodayCubit extends Cubit<TodayState> {
  final GetTodayItemsUseCase getTodayItems;
  final GetStreakUseCase getStreak;
  final GetActivityLogByItemAndDateUseCase getActivityLog;
  final MarkItemDoneUseCase markItemDone;

  TodayCubit(
    this.getTodayItems,
    this.getStreak,
    this.getActivityLog,
    this.markItemDone,
  ) : super(const TodayState());

  Future<void> loadToday() async {
    emit(state.copyWith(status: TodayStatus.loading));
    try {
      final items = await getTodayItems.call();
      final streak = await getStreak.call();
      final date = _todayDateString();
      final completedIds = <int>{};

      for (final item in items) {
        final itemId = item.id;
        if (itemId == null) continue;
        final log = await getActivityLog.call(itemId, date);
        if (log?.status == AppConstants.statusDone) {
          completedIds.add(itemId);
        }
      }

      final total = items.length;
      final completed = completedIds.length;
      final progress = total == 0 ? 0 : ((completed / total) * 100).round();

      emit(
        state.copyWith(
          status: TodayStatus.loaded,
          items: items,
          streak: streak,
          progressPercentage: progress,
          completedActivities: completed,
          totalActivities: total,
          completedItemIds: completedIds,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: TodayStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> markDone(int itemId) async {
    await markItemDone.call(itemId, _todayDateString());
    await loadToday();
  }

  String _todayDateString() {
    return DateTime.now().toString().split(' ')[0];
  }
}
