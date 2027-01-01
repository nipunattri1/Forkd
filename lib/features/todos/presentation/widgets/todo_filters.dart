import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/widgets/filter_tool_bar.dart';
import 'package:forkd/features/todos/presentation/bloc/todos_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TodoFilters extends StatelessWidget {
  const TodoFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodosBloc, TodosState>(
      builder: (context, state) {
        final bloc = context.read<TodosBloc>();
        final types = state.maybeMap(
          data: (d) => d.types,
          orElse: () => <String>{},
        );
        final newestFirst = state.maybeMap(
          data: (d) => d.newestFirst,
          orElse: () => true,
        );
        return FilterToolbar(
          groups: const {
            'Type': ['Merge request', 'Other'],
          },
          selected: types,
          onChanged: (v) => bloc.add(TodosEvent.typesChanged(v)),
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
