import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/repositories/issue_repository.dart';

/// Loads a single issue for the detail screen.
class FetchIssue {
  const FetchIssue(this._repository);

  final IssueRepository _repository;

  Future<IssueEntity> call({required int projectId, required int iid}) =>
      _repository.fetchIssue(projectId: projectId, iid: iid);
}
