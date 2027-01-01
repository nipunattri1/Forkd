import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/features/issues/application/use_cases/fetch_issue.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/repositories/issue_repository.dart';
import 'package:forkd/features/issues/presentation/bloc/issue_detail_bloc.dart';

class _Repository implements IssueRepository {
  _Repository({this.issue, this.error});

  final IssueEntity? issue;
  final Exception? error;
  (int, int)? requested;

  @override
  Future<List<IssueEntity>> fetch() async => const [];

  @override
  Future<IssueEntity> fetchIssue({
    required int projectId,
    required int iid,
  }) async {
    requested = (projectId, iid);
    if (error != null) throw error!;
    return issue!;
  }
}

void main() {
  final issue = IssueEntity(
    id: 84,
    iid: 14,
    projectPath: 'acme/app',
    title: 'Issue title',
    updatedAt: DateTime.utc(2026, 10, 17),
  );

  test('loads an issue by id', () async {
    final repo = _Repository(issue: issue);
    final bloc = IssueDetailBloc(FetchIssue(repo));
    addTearDown(bloc.close);

    bloc.add(
      const IssueDetailEvent.started(projectId: 4, iid: 84),
    );
    final state = await bloc.stream.firstWhere(
      (s) => s.maybeMap(data: (_) => true, orElse: () => false),
    );

    expect(state.maybeMap(data: (d) => d.issue, orElse: () => null), issue);
    expect(repo.requested, (4, 84));
  });

  test('emits error when the detail request fails', () async {
    final bloc = IssueDetailBloc(
      FetchIssue(_Repository(error: Exception('forbidden'))),
    );
    addTearDown(bloc.close);

    bloc.add(
      const IssueDetailEvent.started(projectId: 4, iid: 84),
    );
    final state = await bloc.stream.firstWhere(
      (s) => s.maybeMap(error: (_) => true, orElse: () => false),
    );
    expect(
      state.maybeMap(error: (e) => e.err.toString(), orElse: () => ''),
      contains('forbidden'),
    );
  });
}
