import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';

abstract interface class MergeRequestRepository {
  /// Fetches merge requests for the current account.
  /// Throws on failure; the bloc turns that into an error state.
  Future<List<MergeRequestEntity>> fetch();
}
