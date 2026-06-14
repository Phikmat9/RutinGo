import 'package:equatable/equatable.dart';
import '../../domain/entities/entities.dart';

enum ScheduleStatus { initial, loading, loaded, error }

class ScheduleState extends Equatable {
  final ScheduleStatus status;
  final List<ScheduleEntity> schedules;
  final String? error;

  const ScheduleState({
    this.status = ScheduleStatus.initial,
    this.schedules = const [],
    this.error,
  });

  ScheduleState copyWith({
    ScheduleStatus? status,
    List<ScheduleEntity>? schedules,
    String? error,
  }) {
    return ScheduleState(
      status: status ?? this.status,
      schedules: schedules ?? this.schedules,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, schedules, error];
}
