import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/features/dashboard/application/use_cases/fetch_todos.dart';
import 'package:forkd/features/dashboard/application/use_cases/mark_todo_done.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'todos_bloc.freezed.dart';

@freezed
class TodosEvent with _$TodosEvent {
  /// Initial load.
  const factory TodosEvent.started() = _Started;

  /// Pull-to-refresh: keeps the current list on screen while fetching.
  const factory TodosEvent.refreshed() = _Refreshed;

  const factory TodosEvent.markedDone(int id) = _MarkedDone;

  /// Re-queries the server with the chosen type/action filters.
  const factory TodosEvent.filtersChanged({
    TodoTargetType? targetType,
    TodoAction? action,
  }) = _FiltersChanged;

  const factory TodosEvent.sortChanged({required bool newestFirst}) =
      _SortChanged;
}

@freezed
sealed class TodosState with _$TodosState {
  /// [targetType]/[action] keep the active filters visible while a filtered
  /// request is in flight.
  const factory TodosState.loading({
    TodoTargetType? targetType,
    TodoAction? action,
  }) = _Loading;

  /// [items] is the server-filtered list. Use `visibleItems` for what's on
  /// screen. [isRefreshing] is true while a pull-to-refresh is in flight, so a
  /// refresh always emits a change even when the list is unchanged.
  const factory TodosState.data({
    required List<TodoEntity> items,
    TodoTargetType? targetType,
    TodoAction? action,
    @Default(true) bool newestFirst,
    @Default(false) bool isRefreshing,
  }) = _Data;

  const factory TodosState.error({required Object err}) = _Error;
}

extension VisibleTodos on TodosState {
  /// The sorted list.
  List<TodoEntity> get visibleItems => maybeMap(
    data: (d) => [...d.items]
      ..sort(
        (a, b) => d.newestFirst
            ? b.createdAt.compareTo(a.createdAt)
            : a.createdAt.compareTo(b.createdAt),
      ),
    orElse: () => const [],
  );

  /// Active filters, preserved across loading and data states.
  TodoTargetType? get filterTargetType => maybeMap(
    loading: (l) => l.targetType,
    data: (d) => d.targetType,
    orElse: () => null,
  );

  TodoAction? get filterAction => maybeMap(
    loading: (l) => l.action,
    data: (d) => d.action,
    orElse: () => null,
  );
}

class TodosBloc extends Bloc<TodosEvent, TodosState> {
  TodosBloc(this._fetchTodos, this._markDone)
    : super(const TodosState.loading()) {
    on<_Started>((event, emit) => _load(emit, targetType: null, action: null));
    on<_Refreshed>(_onRefreshed);
    on<_MarkedDone>(_onMarkedDone);
    on<_FiltersChanged>((event, emit) async {
      emit(
        TodosState.loading(targetType: event.targetType, action: event.action),
      );
      await _fetch(emit, targetType: event.targetType, action: event.action);
    });
    on<_SortChanged>((event, emit) {
      final current = state;
      if (current is _Data) {
        emit(current.copyWith(newestFirst: event.newestFirst));
      }
    });
  }

  final FetchTodos _fetchTodos;
  final MarkTodoDone _markDone;

  Future<void> _load(
    Emitter<TodosState> emit, {
    required TodoTargetType? targetType,
    required TodoAction? action,
  }) async {
    emit(TodosState.loading(targetType: targetType, action: action));
    await _fetch(emit, targetType: targetType, action: action);
  }

  Future<void> _onRefreshed(_Refreshed event, Emitter<TodosState> emit) async {
    final current = state;
    if (current is _Data) {
      emit(current.copyWith(isRefreshing: true));
      await _fetch(
        emit,
        targetType: current.targetType,
        action: current.action,
      );
    } else {
      await _load(emit, targetType: null, action: null);
    }
  }

  /// Drops the todo optimistically, then resyncs from the server on failure.
  Future<void> _onMarkedDone(
    _MarkedDone event,
    Emitter<TodosState> emit,
  ) async {
    final current = state;
    if (current is _Data) {
      emit(
        current.copyWith(
          items: current.items.where((t) => t.id != event.id).toList(),
        ),
      );
    }
    try {
      await _markDone(event.id);
    } on Exception catch (e, st) {
      addError(e, st);
      final latest = state;
      await _fetch(
        emit,
        targetType: latest is _Data ? latest.targetType : null,
        action: latest is _Data ? latest.action : null,
      );
    }
  }

  Future<void> _fetch(
    Emitter<TodosState> emit, {
    required TodoTargetType? targetType,
    required TodoAction? action,
  }) async {
    try {
      final items = await _fetchTodos(type: targetType, action: action);
      // Read the state after the await; drop stale responses when filters
      // changed while the request was in flight.
      final current = state;
      if (_isStale(current, targetType, action)) return;
      emit(
        current is _Data
            ? current.copyWith(items: items, isRefreshing: false)
            : TodosState.data(
                items: items,
                targetType: targetType,
                action: action,
              ),
      );
    } on Exception catch (e, st) {
      addError(e, st);
      if (_isStale(state, targetType, action)) return;
      emit(TodosState.error(err: e));
    }
  }

  static bool _isStale(
    TodosState state,
    TodoTargetType? targetType,
    TodoAction? action,
  ) => state.maybeMap(
    loading: (l) => l.targetType != targetType || l.action != action,
    data: (d) => d.targetType != targetType || d.action != action,
    orElse: () => false,
  );
}
