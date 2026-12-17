import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_todos/l10n/l10n.dart';
import 'package:flutter_todos/todos_overview/todos_overview.dart';
import 'package:material_ui/material_ui.dart';

class TodosOverviewFilterButton extends StatelessWidget {
  const TodosOverviewFilterButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeFilter = context.select(
      (TodosOverviewBloc bloc) => bloc.state.filter,
    );

    return PopupMenuButton<TodosViewFilter>(
      shape: const ContinuousRectangleBorder(borderRadius: .all(.circular(16))),
      initialValue: activeFilter,
      tooltip: l10n.todosOverviewFilterTooltip,
      onSelected: (filter) => context.read<TodosOverviewBloc>().add(
        TodosOverviewFilterChanged(filter),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(value: .all, child: Text(l10n.todosOverviewFilterAll)),
        PopupMenuItem(
          value: .activeOnly,
          child: Text(l10n.todosOverviewFilterActiveOnly),
        ),
        PopupMenuItem(
          value: .completedOnly,
          child: Text(l10n.todosOverviewFilterCompletedOnly),
        ),
      ],
      icon: const Icon(Icons.filter_list_rounded),
    );
  }
}
