import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/features/issues/application/use_cases/fetch_issues.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/value_objects/issue_filter.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'issues_bloc.freezed.dart';

@freezed
class IssuesEvent with _$IssuesEvent {
  /// Initial load.
  const factory IssuesEvent.started() = _Started;

  /// Pull-to-refresh: keeps the current list on screen while fetching.
  const factory IssuesEvent.refreshed() = _Refreshed;

  const factory IssuesEvent.filtersChanged({
    required Set<IssueScope> scopes,
    required Set<IssueStatus> statuses,
  }) = _FiltersChanged;

  const factory IssuesEvent.sortChanged(IssueSort sort) = _SortChanged;
}

@freezed
sealed class IssuesState with _$IssuesState {
  const factory IssuesState.loading() = _Loading;

  /// [items] is the full list. Use `visibleItems` for what's on screen.
  const factory IssuesState.data({
    required List<IssueEntity> items,
    @Default(<IssueScope>{}) Set<IssueScope> scopes,
    @Default(<IssueStatus>{}) Set<IssueStatus> statuses,
    @Default(IssueSort.updated) IssueSort sort,
    @Default(false) bool isRefreshing,
  }) = _Data;

  const factory IssuesState.error({required Object err}) = _Error;
}

extension VisibleIssues on IssuesState {
  /// The filtered and sorted list.
  List<IssueEntity> get visibleItems => maybeMap(
    data: (d) {
      final list =
          d.items.where((issue) {
            final scopeMatches =
                d.scopes.isEmpty || issue.scopes.any(d.scopes.contains);
            final statusMatches =
                d.statuses.isEmpty || d.statuses.contains(_status(issue));
            return scopeMatches && statusMatches;
          }).toList()..sort(
            (a, b) => d.sort == IssueSort.created
                ? (b.createdAt ?? b.updatedAt).compareTo(
                    a.createdAt ?? a.updatedAt,
                  )
                : b.updatedAt.compareTo(a.updatedAt),
          );
      return list;
    },
    orElse: () => const [],
  );

  static IssueStatus _status(IssueEntity issue) =>
      issue.state == IssueState.closed ? IssueStatus.closed : IssueStatus.opened;
}

class IssuesBloc extends Bloc<IssuesEvent, IssuesState> {
  IssuesBloc(this._fetchIssues) : super(const IssuesState.loading()) {
    on<_Started>((event, emit) => _load(emit));
    on<_Refreshed>(_onRefreshed);
    on<_FiltersChanged>((event, emit) {
      final current = state;
      if (current is _Data) {
        emit(current.copyWith(scopes: event.scopes, statuses: event.statuses));
      }
    });
    on<_SortChanged>((event, emit) {
      final current = state;
      if (current is _Data) emit(current.copyWith(sort: event.sort));
    });
  }

  final FetchIssues _fetchIssues;

  Future<void> _load(Emitter<IssuesState> emit) async {
    emit(const IssuesState.loading());
    await _fetch(emit);
  }

  Future<void> _onRefreshed(_Refreshed event, Emitter<IssuesState> emit) async {
    final current = state;
    if (current is _Data) {
      emit(current.copyWith(isRefreshing: true));
      await _fetch(emit);
    } else {
      await _load(emit);
    }
  }

  Future<void> _fetch(Emitter<IssuesState> emit) async {
    try {
      final items = await _fetchIssues();
      // Read the state after the await, to keep filters changed meanwhile.
      final current = state;
      emit(
        current is _Data
            ? current.copyWith(items: items, isRefreshing: false)
            : IssuesState.data(items: items),
      );
    } on Exception catch (e, st) {
      addError(e, st);
      emit(IssuesState.error(err: e));
    }
  }
}
