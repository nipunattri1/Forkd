import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/widgets/filter_tool_bar.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:forkd/features/todos/presentation/bloc/todos_bloc.dart';
import 'package:forkd/features/todos/presentation/widgets/todo_filter_sheet.dart';
import 'package:material_ui/material_ui.dart';

T? _search<T>(Iterable<T> values, bool Function(T) test) {
  for (final value in values) {
    if (test(value)) return value;
  }
  return null;
}

class TodoFilters extends StatelessWidget {
  const TodoFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodosBloc, TodosState>(
      builder: (context, state) {
        final bloc = context.read<TodosBloc>();
        final selectedType = state.filterTargetType;
        final selectedAction = state.filterAction;
        final newestFirst = state.maybeMap(
          data: (d) => d.newestFirst,
          orElse: () => true,
        );
        return FilterToolbar(
          groups: const <String, List<String>>{},
          selected: {
            if (selectedType != null) selectedType.label,
            if (selectedAction != null) selectedAction.filterLabel,
          },
          onChanged: (values) => bloc.add(
            TodosEvent.filtersChanged(
              targetType: _search(
                TodoTargetType.values,
                (t) => t.apiName != null && values.contains(t.label),
              ),
              action: _search(
                TodoAction.values,
                (a) => a.apiName != null && values.contains(a.filterLabel),
              ),
            ),
          ),
          onFilterTap: () async {
            final result = await showTodoFilterSheet(
              context,
              targetType: selectedType,
              action: selectedAction,
            );
            if (result == null) return;
            if (result.targetType == selectedType &&
                result.action == selectedAction) {
              return;
            }
            bloc.add(
              TodosEvent.filtersChanged(
                targetType: result.targetType,
                action: result.action,
              ),
            );
          },
          sortOptions: const ['Newest first', 'Oldest first'],
          sort: newestFirst ? 'Newest first' : 'Oldest first',
          onSort: (v) => bloc.add(
            TodosEvent.sortChanged(newestFirst: v == 'Newest first'),
          ),
        );
      },
    );
  }
}
