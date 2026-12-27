import 'package:bloc_concurrency_visualizer/timeline/timeline.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// {@template timeline_page}
/// The timeline page which displays the timelines for the various
/// bloc concurrency transformers.
/// {@endtemplate}
class TimelinePage extends StatelessWidget {
  /// {@macro timeline_page}
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bloc Concurrency Visualizer'),
        forceMaterialTransparency: true,
      ),
      body: ListView.builder(
        itemCount: Transformer.values.length,
        itemBuilder: (_, i) => TimelineView(transformer: Transformer.values[i]),
      ),
    );
  }
}

class TimelineView extends StatefulWidget {
  const TimelineView({required this.transformer, super.key});

  final Transformer transformer;

  @override
  State<TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<TimelineView>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(seconds: 10);
  static const _spacing = 8.0;

  late final TimelineBloc _bloc;
  late final AnimationController _timelineController;

  @override
  void initState() {
    super.initState();
    _timelineController = AnimationController(vsync: this, duration: _duration)
      ..addListener(_onAnimation);

    _bloc = TimelineBloc(
      transformer: widget.transformer,
      now: () => _timelineController.value,
    );
  }

  void _onAnimation() {
    if (_timelineController.isCompleted) {
      _bloc.add(const TimelineCompleted());
      _timelineController.reset();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timelineController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final buttonStyle = OutlinedButton.styleFrom(
      shape: const BeveledRectangleBorder(),
      side: const BorderSide(width: 0.5),
      padding: const .symmetric(horizontal: 24, vertical: 12),
    );

    final title = Text(
      widget.transformer.title,
      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: .bold),
    );

    final description = Text(
      widget.transformer.description,
      style: theme.textTheme.bodyMedium,
    );

    final addTaskButton = OutlinedButton(
      style: buttonStyle,
      onPressed: () {
        _bloc.add(const TimelineTaskQueued());
        if (!_timelineController.isAnimating) _timelineController.forward();
      },
      child: const Text('add task'),
    );

    final resetButton = OutlinedButton(
      style: buttonStyle,
      onPressed: () {
        _bloc.add(const TimelineReset());
        _timelineController.reset();
      },
      child: const Text('reset'),
    );

    final actions = Row(
      spacing: _spacing,
      children: [addTaskButton, resetButton],
    );

    final timeline = BlocBuilder<TimelineBloc, TimelineState>(
      bloc: _bloc,
      builder: (context, state) => _Timeline(
        cursorPosition: _timelineController.value,
        tasks: [...state.tasks.values],
      ),
    );

    const gap = SizedBox(height: _spacing);

    return Padding(
      padding: const .all(_spacing),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [title, description, gap, actions, gap, timeline],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.tasks, required this.cursorPosition});

  final double cursorPosition;
  final List<Task> tasks;

  static const _height = 100.0;
  static const _barCount = 4;
  static const _barSpacing = 6.5;
  static const _barHeight = _height / 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    final background = Positioned.fill(
      child: SizedBox(
        width: width,
        height: _height,
        child: DecoratedBox(decoration: BoxDecoration(border: .all())),
      ),
    );

    final cursor = Positioned(
      left: width * cursorPosition,
      child: SizedBox(
        width: 1,
        height: _height,
        child: DecoratedBox(
          decoration: BoxDecoration(border: .all(), color: Colors.black),
        ),
      ),
    );

    final instructions = Align(
      child: Column(
        mainAxisSize: .min,
        children: [
          Text(
            'timeline is empty',
            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: .bold),
          ),
          const Text('tap "add task" to enqueue tasks'),
        ],
      ),
    );

    return SizedBox(
      width: width,
      height: _height,
      child: Stack(
        children: [
          background,
          cursor,
          if (tasks.isEmpty) instructions,
          for (final (index, task) in tasks.indexed) ...[
            _BarBackground(
              left: width * task.start,
              top: (index % _barCount) * (_barHeight + _barSpacing),
              height: _barHeight,
              value: cursorPosition,
              task: task,
            ),
            _BarForeground(
              left: width * task.start,
              top: (index % _barCount) * (_barHeight + _barSpacing),
              height: _barHeight,
              width: width,
              task: task,
              text: Text(
                '#${index + 1} ${task.status.text}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: task.status.color,
                  decoration: task.isCanceled ? .lineThrough : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarBackground extends StatelessWidget {
  const _BarBackground({
    required this.left,
    required this.top,
    required this.height,
    required this.value,
    required this.task,
  });

  final double left;
  final double top;
  final double height;
  final double value;
  final Task task;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Positioned(
      left: left,
      top: top,
      child: SizedBox(
        width: (((task.end ?? value) - task.start) * width).abs(),
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: task.isCanceled
                ? Border(left: BorderSide(color: task.status.borderColor))
                : .all(color: task.status.borderColor),
            color: task.status.fillColor,
          ),
        ),
      ),
    );
  }
}

class _BarForeground extends StatelessWidget {
  const _BarForeground({
    required this.left,
    required this.top,
    required this.height,
    required this.width,
    required this.text,
    required this.task,
  });

  final double left;
  final double top;
  final double height;
  final double width;
  final Text text;
  final Task task;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      child: SizedBox(
        width: 100,
        height: height,
        child: Padding(padding: const .only(left: 4), child: text),
      ),
    );
  }
}

extension on TaskStatus {
  String get text => switch (this) {
    .queued => 'Queued',
    .running => 'Running',
    .finished => 'Finished',
    .canceled => 'Canceled',
  };

  Color get borderColor => switch (this) {
    .queued => Colors.orange.shade800,
    .running => Colors.lightBlue.shade800,
    .finished => Colors.greenAccent.shade700,
    .canceled => Colors.grey.shade800,
  };

  Color get fillColor => switch (this) {
    .queued => Colors.orange.shade300,
    .running => Colors.lightBlue.shade300,
    .finished => Colors.greenAccent.shade200,
    .canceled => Colors.transparent,
  };

  Color get color => switch (this) {
    .queued => Colors.black,
    .running => Colors.black,
    .finished => Colors.black,
    .canceled => Colors.grey.shade700,
  };
}

extension on Transformer {
  String get title => switch (this) {
    .concurrent => 'Concurrent',
    .sequential => 'Sequential',
    .droppable => 'Droppable',
    .restartable => 'Restartable',
  };

  String get description => switch (this) {
    .concurrent => 'Process all tasks in parallel.',
    .sequential => 'Process tasks in order, one at a time.',
    .restartable => 'Only process the most recent task.',
    .droppable => 'Ignore new tasks if a task is processing.',
  };
}
