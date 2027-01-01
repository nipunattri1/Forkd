import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';
import 'package:forkd/features/dashboard/domain/repositories/merge_request_repository.dart';

/// Loads the merge requests shown on the dashboard.
class FetchMergeRequests {
  const FetchMergeRequests(this._repository);

  final MergeRequestRepository _repository;

  Future<List<MergeRequestEntity>> call() => _repository.fetch();
}
