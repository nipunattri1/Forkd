import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/features/dashboard/application/use_cases/fetch_merge_requests.dart';
import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';
import 'package:forkd/features/dashboard/domain/value_objects/merge_request_filter.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'merge_requests_bloc.freezed.dart';

@freezed
class MergeRequestsEvent with _$MergeRequestsEvent {
  /// Initial load.
  const factory MergeRequestsEvent.started() = _Started;

  /// Pull-to-refresh: keeps the current list on screen while fetching.
  const factory MergeRequestsEvent.refreshed() = _Refreshed;

  const factory MergeRequestsEvent.filtersChanged({
    required Set<MrScope> scopes,
    required Set<MrStatus> statuses,
  }) = _FiltersChanged;

  const factory MergeRequestsEvent.sortChanged(MrSort sort) = _SortChanged;
}

@freezed
sealed class MergeRequestsState with _$MergeRequestsState {
  const factory MergeRequestsState.loading() = _Loading;

  /// [items] is the full list. Use `visibleItems` for what's on screen.
  /// [isRefreshing] is true while a pull-to-refresh is in flight, so a refresh
  /// always emits a change even when the list is unchanged.
  const factory MergeRequestsState.data({
    required List<MergeRequestEntity> items,
    @Default(<MrScope>{}) Set<MrScope> scopes,
    @Default(<MrStatus>{}) Set<MrStatus> statuses,
    @Default(MrSort.updated) MrSort sort,
    @Default(false) bool isRefreshing,
  }) = _Data;

  const factory MergeRequestsState.error({required Object err}) = _Error;
}

extension VisibleMergeRequests on MergeRequestsState {
  /// The filtered and sorted list.
  List<MergeRequestEntity> get visibleItems => maybeMap(
    data: (d) {
      final list =
          d.items.where((mr) {
            final scopeMatches =
                d.scopes.isEmpty || mr.scopes.any(d.scopes.contains);
            final statusMatches =
                d.statuses.isEmpty || d.statuses.contains(mr.state);
            return scopeMatches && statusMatches;
          }).toList()..sort(
            (a, b) => d.sort == MrSort.created
                ? (b.createdAt ?? b.updatedAt).compareTo(
                    a.createdAt ?? a.updatedAt,
                  )
                : b.updatedAt.compareTo(a.updatedAt),
          );
      return list;
    },
    orElse: () => const [],
  );
}

class MergeRequestsBloc extends Bloc<MergeRequestsEvent, MergeRequestsState> {
  MergeRequestsBloc(this._fetchMergeRequests)
    : super(const MergeRequestsState.loading()) {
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

  final FetchMergeRequests _fetchMergeRequests;

  Future<void> _load(Emitter<MergeRequestsState> emit) async {
    emit(const MergeRequestsState.loading());
    await _fetch(emit);
  }

  Future<void> _onRefreshed(
    _Refreshed event,
    Emitter<MergeRequestsState> emit,
  ) async {
    final current = state;
    if (current is _Data) {
      emit(current.copyWith(isRefreshing: true));
      await _fetch(emit);
    } else {
      await _load(emit);
    }
  }

  Future<void> _fetch(Emitter<MergeRequestsState> emit) async {
    try {
      final items = await _fetchMergeRequests();
      // Read the state after the await, to keep filters changed meanwhile.
      final current = state;
      emit(
        current is _Data
            ? current.copyWith(items: items, isRefreshing: false)
            : MergeRequestsState.data(items: items),
      );
    } on Exception catch (e, st) {
      addError(e, st);
      emit(MergeRequestsState.error(err: e));
    }
  }
}
