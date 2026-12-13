part of 'timeline_bloc.dart';

sealed class TimelineEvent {
  const TimelineEvent();
}

final class TimelineTaskQueued extends TimelineEvent {
  const TimelineTaskQueued();
}

final class _TimelineTaskAdded extends TimelineEvent {
  const _TimelineTaskAdded({required this.task});

  final Task task;
}

final class TimelineCompleted extends TimelineEvent {
  const TimelineCompleted();
}

final class TimelineReset extends TimelineEvent {
  const TimelineReset();
}
