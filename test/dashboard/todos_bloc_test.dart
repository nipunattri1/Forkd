import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/features/dashboard/application/use_cases/fetch_todos.dart';
import 'package:forkd/features/dashboard/application/use_cases/mark_todo_done.dart';
import 'package:forkd/features/dashboard/domain/repositories/todo_repository.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:forkd/features/todos/presentation/bloc/todos_bloc.dart';

class _FakeRepo implements TodoRepository {
  final calls = <(TodoTargetType?, TodoAction?)>[];

  @override
  Future<List<TodoEntity>> fetch({
    TodoTargetType? type,
    TodoAction? action,
  }) async {
    calls.add((type, action));
    return [
      TodoEntity(
        id: 1,
        action: TodoAction.assigned,
        targetType: type ?? TodoTargetType.issue,
        title: 'x',
        projectPath: 'acme/app',
        iid: 1,
        createdAt: DateTime(2026),
      ),
    ];
  }

  @override
  Future<void> markDone(int id) async {}
}

bool _isData(TodosState state) =>
    state.maybeMap(data: (_) => true, orElse: () => false);

void main() {
  test('filtersChanged queries the repository server-side', () async {
    final repo = _FakeRepo();
    final bloc = TodosBloc(FetchTodos(repo), MarkTodoDone(repo));
    addTearDown(bloc.close);

    final started = bloc.stream.firstWhere(_isData);
    bloc.add(const TodosEvent.started());
    await started;
    expect(repo.calls.last, (null, null));

    final loading = bloc.stream.firstWhere(
      (s) => s.maybeMap(
        loading: (l) =>
            l.targetType == TodoTargetType.mergeRequest &&
            l.action == TodoAction.reviewRequested,
        orElse: () => false,
      ),
    );
    final filtered = bloc.stream.firstWhere(_isData);
    bloc.add(
      const TodosEvent.filtersChanged(
        targetType: TodoTargetType.mergeRequest,
        action: TodoAction.reviewRequested,
      ),
    );
    await loading;
    final data = await filtered;
    expect(repo.calls.last, (
      TodoTargetType.mergeRequest,
      TodoAction.reviewRequested,
    ));
    final d = data.maybeMap(data: (d) => d, orElse: () => null);
    expect(d, isNotNull);
    expect(d!.targetType, TodoTargetType.mergeRequest);
    expect(d.action, TodoAction.reviewRequested);
    expect(d.items.single.targetType, TodoTargetType.mergeRequest);
  });
}
