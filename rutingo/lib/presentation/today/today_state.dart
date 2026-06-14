import 'package:equatable/equatable.dart';
import '../../domain/entities/entities.dart';

enum TodayStatus { initial, loading, loaded, error }

class TodayState extends Equatable {
  final TodayStatus status;
  final List<ScheduleItemEntity> items;
  final int progressPercentage;
  final int completedActivities;
  final int totalActivities;
  final int streak;
  final Set<int> completedItemIds;
  final String? errorMessage;

  const TodayState({
    this.status = TodayStatus.initial,
    this.items = const [],
    this.progressPercentage = 0,
    this.completedActivities = 0,
    this.totalActivities = 0,
    this.streak = 0,
    this.completedItemIds = const {},
    this.errorMessage,
  });

  TodayState copyWith({
    TodayStatus? status,
    List<ScheduleItemEntity>? items,
    int? progressPercentage,
    int? completedActivities,
    int? totalActivities,
    int? streak,
    Set<int>? completedItemIds,
    String? errorMessage,
  }) {
    return TodayState(
      status: status ?? this.status,
      items: items ?? this.items,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      completedActivities: completedActivities ?? this.completedActivities,
      totalActivities: totalActivities ?? this.totalActivities,
      streak: streak ?? this.streak,
      completedItemIds: completedItemIds ?? this.completedItemIds,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    progressPercentage,
    completedActivities,
    totalActivities,
    streak,
    completedItemIds,
    errorMessage,
  ];
}
