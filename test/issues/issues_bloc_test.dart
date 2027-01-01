import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/features/issues/application/use_cases/fetch_issues.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/repositories/issue_repository.dart';
import 'package:forkd/features/issues/domain/value_objects/issue_filter.dart';
import 'package:forkd/features/issues/presentation/bloc/issues_bloc.dart';

class _FakeRepository implements IssueRepository {
  _FakeRepository(this.items);

  final List<IssueEntity> items;
  int calls = 0;

  @override
  Future<List<IssueEntity>> fetch() async {
    calls++;
    return items;
  }

  @override
  Future<IssueEntity> fetchIssue({required int projectId, required int iid}) async => items.first;
}

IssueEntity _issue({
  required int iid,
  required IssueState state,
  required DateTime updatedAt,
  required DateTime createdAt,
  required Set<IssueScope> scopes,
}) => IssueEntity(
  id: iid,
  iid: iid,
  projectPath: 'acme/app',
  title: 'Issue $iid',
  updatedAt: updatedAt,
  createdAt: createdAt,
  state: state,
  scopes: scopes,
);

void main() {
  final items = [
    _issue(
      iid: 1,
      state: IssueState.opened,
      updatedAt: DateTime.utc(2026, 10, 17),
      createdAt: DateTime.utc(2026, 10),
      scopes: {IssueScope.assignedToYou},
    ),
    _issue(
      iid: 2,
      state: IssueState.closed,
      updatedAt: DateTime.utc(2026, 10, 16),
      createdAt: DateTime.utc(2026, 10, 3),
      scopes: {IssueScope.createdByYou},
    ),
  ];

  test(
    'filters locally by scope and status without refetching and sorts',
    () async {
      final repository = _FakeRepository(items);
      final bloc = IssuesBloc(FetchIssues(repository));
      addTearDown(bloc.close);

      bloc.add(const IssuesEvent.started());
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(data: (_) => true, orElse: () => false),
      );

      bloc.add(
        const IssuesEvent.filtersChanged(
          scopes: {IssueScope.assignedToYou},
          statuses: {IssueStatus.opened},
        ),
      );
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(
          data: (d) => d.scopes.contains(IssueScope.assignedToYou),
          orElse: () => false,
        ),
      );
      expect(bloc.state.visibleItems.map((i) => i.iid), [1]);

      bloc.add(const IssuesEvent.sortChanged(IssueSort.created));
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(
          data: (d) => d.sort == IssueSort.created,
          orElse: () => false,
        ),
      );
      bloc.add(
        const IssuesEvent.filtersChanged(scopes: {}, statuses: {}),
      );
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(data: (d) => d.scopes.isEmpty, orElse: () => false),
      );

      expect(bloc.state.visibleItems.map((i) => i.iid), [2, 1]);
      expect(repository.calls, 1);
    },
  );

  test('emits error when fetch fails', () async {
    final bloc = IssuesBloc(FetchIssues(_FailingRepository()));
    addTearDown(bloc.close);

    bloc.add(const IssuesEvent.started());
    final state = await bloc.stream.firstWhere(
      (s) => s.maybeMap(error: (_) => true, orElse: () => false),
    );
    expect(state, isA<IssuesState>());
  });
}

class _FailingRepository implements IssueRepository {
  @override
  Future<List<IssueEntity>> fetch() async => throw Exception('boom');

  @override
  Future<IssueEntity> fetchIssue({required int projectId, required int iid}) async => throw Exception('boom');
}
