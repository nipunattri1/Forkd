import 'package:forkd/features/todos/domain/entities/todo_entity.dart';

abstract interface class TodoRepository {
  /// Pending todos for the current account, optionally filtered server-side by
  /// [type] and [action]. Throws on failure; the bloc turns that into an error
  /// state.
  Future<List<TodoEntity>> fetch({TodoTargetType? type, TodoAction? action});

  /// Marks the todo with [id] as done on the server.
  Future<void> markDone(int id);
}
