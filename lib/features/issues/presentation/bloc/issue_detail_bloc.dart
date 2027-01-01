import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/features/issues/application/use_cases/fetch_issue.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'issue_detail_bloc.freezed.dart';

@freezed
sealed class IssueDetailEvent with _$IssueDetailEvent {
  const factory IssueDetailEvent.started({
    required int projectId,
    required int iid,
  }) = _Started;

  const factory IssueDetailEvent.refreshed({
    required int projectId,
    required int iid,
  }) = _Refreshed;
}

@freezed
sealed class IssueDetailState with _$IssueDetailState {
  const factory IssueDetailState.loading() = _Loading;
  const factory IssueDetailState.data({
    required IssueEntity issue,
    @Default(false) bool isRefreshing,
  }) = _Data;
  const factory IssueDetailState.error({required Object err}) = _Error;
}

class IssueDetailBloc extends Bloc<IssueDetailEvent, IssueDetailState> {
  IssueDetailBloc(this._fetchIssue) : super(const IssueDetailState.loading()) {
    on<_Started>(
      (event, emit) =>
          _load(projectId: event.projectId, iid: event.iid, emit: emit),
    );
    on<_Refreshed>(_onRefreshed);
  }

  final FetchIssue _fetchIssue;

  Future<void> _load({
    required int projectId,
    required int iid,
    required Emitter<IssueDetailState> emit,
  }) async {
    emit(const IssueDetailState.loading());
    await _fetch(projectId: projectId, iid: iid, emit: emit);
  }

  Future<void> _onRefreshed(
    _Refreshed event,
    Emitter<IssueDetailState> emit,
  ) async {
    final current = state;
    if (current is _Data) {
      emit(current.copyWith(isRefreshing: true));
      await _fetch(projectId: event.projectId, iid: event.iid, emit: emit);
    } else {
      await _load(projectId: event.projectId, iid: event.iid, emit: emit);
    }
  }

  Future<void> _fetch({
    required int projectId,
    required int iid,
    required Emitter<IssueDetailState> emit,
  }) async {
    try {
      final issue = await _fetchIssue(projectId: projectId, iid: iid);
      emit(IssueDetailState.data(issue: issue));
    } on Exception catch (e, st) {
      addError(e, st);
      emit(IssueDetailState.error(err: e));
    }
  }
}
