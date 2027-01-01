import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/features/dashboard/data/platforms/gitlab/gitlab_merge_request_repository.dart';
import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';
import 'package:forkd/features/dashboard/domain/value_objects/merge_request_filter.dart';

void main() {
  group('GitlabMergeRequestRepository.fromMap', () {
    test('maps all GitLab MR fields to domain entity', () {
      final entity = GitlabMergeRequestRepository.fromMap({
        'iid': 482,
        'project_id': 17,
        'project': {'path_with_namespace': 'acme/payments-api'},
        'title': 'Fix rounding drift in ledger totals',
        'source_branch': 'fix/ledger-rounding',
        'target_branch': 'main',
        'updated_at': '2026-10-17T10:00:00.000Z',
        'created_at': '2026-10-15T08:00:00.000Z',
        'state': 'opened',
        'detailed_merge_status': 'unblocked',
        'user_notes_count': 6,
        'labels': [
          'bug',
          {'name': 'priority', 'color': '#ff0000'},
        ],
      });

      expect(entity.projectPath, 'acme/payments-api');
      expect(entity.iid, 482);
      expect(entity.title, 'Fix rounding drift in ledger totals');
      expect(entity.sourceBranch, 'fix/ledger-rounding');
      expect(entity.targetBranch, 'main');
      expect(entity.pipeline, PipelineStatus.success);
      expect(entity.comments, 6);
      expect(entity.labels.map((l) => l.name), ['bug', 'priority']);
      expect(entity.state, MrStatus.opened);
      expect(entity.createdAt, DateTime.utc(2026, 10, 15, 8));
    });

    test('maps blocked detailed_merge_status to failed', () {
      final entity = GitlabMergeRequestRepository.fromMap({
        'iid': 1,
        'project_id': 9,
        'project': {'path_with_namespace': 'platform/infra-modules'},
        'title': 'Draft: Bump terraform',
        'source_branch': 'chore/tf',
        'target_branch': 'main',
        'updated_at': '2026-10-17T10:00:00.000Z',
        'detailed_merge_status': 'blocked',
      });
      expect(entity.pipeline, PipelineStatus.failed);
    });

    test('maps manual detailed_merge_status to manual', () {
      final entity = GitlabMergeRequestRepository.fromMap({
        'iid': 2,
        'project_id': 3,
        'project': {'path_with_namespace': 'docs/handbook'},
        'title': 'Update policy',
        'source_branch': 'docs/oncall',
        'target_branch': 'main',
        'updated_at': '2026-10-17T10:00:00.000Z',
        'detailed_merge_status': 'manual',
      });
      expect(entity.pipeline, PipelineStatus.manual);
    });

    test('falls back when project object is missing', () {
      final entity = GitlabMergeRequestRepository.fromMap({
        'iid': 1,
        'project_id': 9,
        'title': 'x',
        'source_branch': 'a',
        'target_branch': 'b',
        'updated_at': '2026-10-17T10:00:00.000Z',
        'detailed_merge_status': 'unblocked',
      });
      expect(entity.projectPath, 'project_9');
    });

    test('maps merged and closed states', () {
      Map<String, dynamic> raw(String state) => {
        'iid': 1,
        'project_id': 9,
        'project': {'path_with_namespace': 'acme/app'},
        'title': 'x',
        'source_branch': 'a',
        'target_branch': 'b',
        'updated_at': '2026-10-17T10:00:00.000Z',
        'detailed_merge_status': 'unblocked',
        'state': state,
      };

      expect(
        GitlabMergeRequestRepository.fromMap(raw('merged')).state,
        MrStatus.merged,
      );
      expect(
        GitlabMergeRequestRepository.fromMap(raw('closed')).state,
        MrStatus.closed,
      );
    });

    test('handles absent labels gracefully', () {
      final entity = GitlabMergeRequestRepository.fromMap({
        'iid': 1,
        'project_id': 3,
        'project': {'path_with_namespace': 'docs/handbook'},
        'title': 'x',
        'source_branch': 'a',
        'target_branch': 'b',
        'updated_at': '2026-10-17T10:00:00.000Z',
        'detailed_merge_status': 'unblocked',
      });
      expect(entity.labels, isEmpty);
    });
  });

  group('mergeScoped', () {
    test('dedupes MRs across scopes and unions their scopes', () {
      Map<String, dynamic> raw(int iid, String project) => {
        'iid': iid,
        'project_id': 9,
        'project': {'path_with_namespace': project},
        'title': 'x',
        'source_branch': 'a',
        'target_branch': 'b',
        'updated_at': '2026-10-17T10:00:00.000Z',
        'detailed_merge_status': 'unblocked',
      };

      final merged = GitlabMergeRequestRepository.mergeScoped({
        MrScope.assignedToYou: [raw(1, 'acme/app')],
        MrScope.reviewRequested: [raw(1, 'acme/app'), raw(2, 'acme/lib')],
        MrScope.createdByYou: [raw(2, 'acme/lib')],
      });

      expect(merged.length, 2);
      final first = merged.firstWhere((m) => m.iid == 1);
      expect(first.scopes, {MrScope.assignedToYou, MrScope.reviewRequested});
      final second = merged.firstWhere((m) => m.iid == 2);
      expect(second.scopes, {MrScope.reviewRequested, MrScope.createdByYou});
    });
  });

  group('query param mapping', () {
    test('mapScope', () {
      expect(
        GitlabMergeRequestRepository.mapScope(MrScope.assignedToYou),
        'assigned_to_me',
      );
      expect(
        GitlabMergeRequestRepository.mapScope(MrScope.reviewRequested),
        'all',
      );
      expect(
        GitlabMergeRequestRepository.mapScope(MrScope.createdByYou),
        'created_by_me',
      );
    });
  });
}
