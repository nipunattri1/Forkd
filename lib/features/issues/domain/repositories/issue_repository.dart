import 'package:forkd/features/issues/domain/entities/issue_entity.dart';

abstract interface class IssueRepository {
  /// Issues relevant to the active account, deduplicated across scopes.
  Future<List<IssueEntity>> fetch();

  /// Retrieves a single issue from its project using the project-scoped API.
  Future<IssueEntity> fetchIssue({required int projectId, required int iid});
}
