import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/features/dashboard/presentation/mappers/todo_presenter.dart';
import 'package:forkd/features/dashboard/presentation/widgets/dashboard_states.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:forkd/features/todos/presentation/bloc/todos_bloc.dart';
import 'package:forkd/features/todos/presentation/widgets/todo_tile.dart';
import 'package:material_ui/material_ui.dart';

class TodoFeed extends StatelessWidget {
  const TodoFeed({super.key});

  /// Refreshes the todo list and waits for the reload to settle.
  Future<void> _reload(BuildContext context) async {
    context.read<TodosBloc>().add(const TodosEvent.refreshed());
    await context.read<TodosBloc>().stream.firstWhere(
      (s) => s.map(
        loading: (_) => false,
        error: (_) => true,
        data: (d) => !d.isRefreshing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodosBloc, TodosState>(
      builder: (context, state) => state.map(
        loading: (_) =>
            const DashboardPlaceholder(child: CircularProgressIndicator()),
        error: (e) => RefreshIndicator(
          onRefresh: () => _reload(context),
          child: DashboardPlaceholder(
            child: DashboardErrorView(
              title: 'Failed to load to-dos',
              message: e.err.toString(),
              color: Theme.of(context).colorScheme.error,
              onRetry: () =>
                  context.read<TodosBloc>().add(const TodosEvent.started()),
            ),
          ),
        ),
        data: (d) => RefreshIndicator(
          onRefresh: () => _reload(context),
          child: state.visibleItems.isEmpty
              ? const DashboardPlaceholder(child: Text('Nothing to do'))
              : _TodoList(items: state.visibleItems),
        ),
      ),
    );
  }
}

/// The To-Do rows grouped under Today / Yesterday / Earlier headers.
class _TodoList extends StatelessWidget {
  const _TodoList({required this.items});

  final List<TodoEntity> items;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    TodoGroup? group;
    for (final item in items) {
      final next = todoGroupFor(item.createdAt);
      if (next != group) {
        group = next;
        children.add(_GroupHeader(next.label));
      }
      children
        ..add(TodoTile(item: item, onMarkDone: () => _markDone(context, item)))
        ..add(const Divider());
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: children,
    );
  }

  /// Removes the row optimistically. If the server call fails the bloc
  /// re-fetches, which brings the row back.
  void _markDone(BuildContext context, TodoEntity item) {
    context.read<TodosBloc>().add(TodosEvent.markedDone(item.id));
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.s),
      child: Text(label, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
