import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/features/dashboard/application/use_cases/fetch_merge_requests.dart';
import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';
import 'package:forkd/features/dashboard/domain/repositories/merge_request_repository.dart';
import 'package:forkd/features/dashboard/domain/value_objects/merge_request_filter.dart';
import 'package:forkd/features/dashboard/presentation/bloc/merge_requests_bloc.dart';

class _FakeRepository implements MergeRequestRepository {
  _FakeRepository(this.items);

  final List<MergeRequestEntity> items;
  int calls = 0;

  @override
  Future<List<MergeRequestEntity>> fetch() async {
    calls++;
    return items;
  }
}

MergeRequestEntity _mr({
  required int iid,
  required MrStatus state,
  required DateTime updatedAt,
  required DateTime createdAt,
  required Set<MrScope> scopes,
}) => MergeRequestEntity(
  projectPath: 'acme/app',
  iid: iid,
  updatedAt: updatedAt,
  createdAt: createdAt,
  state: state,
  scopes: scopes,
  title: 'MR $iid',
  sourceBranch: 'feature',
  targetBranch: 'main',
  pipeline: PipelineStatus.success,
  comments: 0,
);

void main() {
  final items = [
    _mr(
      iid: 1,
      state: MrStatus.opened,
      updatedAt: DateTime.utc(2026, 10, 17),
      createdAt: DateTime.utc(2026, 10),
      scopes: {MrScope.assignedToYou},
    ),
    _mr(
      iid: 2,
      state: MrStatus.merged,
      updatedAt: DateTime.utc(2026, 10, 16),
      createdAt: DateTime.utc(2026, 10, 3),
      scopes: {MrScope.reviewRequested},
    ),
  ];

  test(
    'filters locally without refetching and sorts by created date',
    () async {
      final repository = _FakeRepository(items);
      final bloc = MergeRequestsBloc(FetchMergeRequests(repository));
      addTearDown(bloc.close);

      bloc.add(const MergeRequestsEvent.started());
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(data: (_) => true, orElse: () => false),
      );

      bloc.add(
        const MergeRequestsEvent.filtersChanged(
          scopes: {MrScope.assignedToYou},
          statuses: {MrStatus.opened},
        ),
      );
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(
          data: (d) => d.scopes.contains(MrScope.assignedToYou),
          orElse: () => false,
        ),
      );
      expect(bloc.state.visibleItems.map((m) => m.iid), [1]);

      bloc.add(const MergeRequestsEvent.sortChanged(MrSort.created));
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(
          data: (d) => d.sort == MrSort.created,
          orElse: () => false,
        ),
      );
      bloc.add(
        const MergeRequestsEvent.filtersChanged(scopes: {}, statuses: {}),
      );
      await bloc.stream.firstWhere(
        (s) => s.maybeMap(data: (d) => d.scopes.isEmpty, orElse: () => false),
      );

      expect(bloc.state.visibleItems.map((m) => m.iid), [2, 1]);
      expect(repository.calls, 1);
    },
  );
}
