import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/repositories/issue_repository.dart';

/// Loads the issues shown on the dashboard's Issues tab.
class FetchIssues {
  const FetchIssues(this._repository);

  final IssueRepository _repository;

  Future<List<IssueEntity>> call() => _repository.fetch();
}
