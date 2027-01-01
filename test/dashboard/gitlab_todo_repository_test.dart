import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/features/dashboard/data/platforms/gitlab/gitlab_todo_repository.dart';
import 'package:forkd/features/dashboard/presentation/mappers/todo_presenter.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';

void main() {
  group('GitlabTodoRepository.fromMap', () {
    test('maps a review-request merge request todo', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 102,
        'project_id': 17,
        'project': {'path_with_namespace': 'acme/web-checkout'},
        'author': {'name': 'Priya Nair'},
        'action_name': 'review_requested',
        'target_type': 'MergeRequest',
        'target': {'iid': 1207, 'title': 'Replace deprecated Stripe SDK calls'},
        'created_at': '2026-10-17T10:00:00.000Z',
      });

      expect(todo.id, 102);
      expect(todo.authorName, 'Priya Nair');
      expect(todo.action, TodoAction.reviewRequested);
      expect(todo.targetType, TodoTargetType.mergeRequest);
      expect(todo.title, 'Replace deprecated Stripe SDK calls');
      expect(todo.projectPath, 'acme/web-checkout');
      expect(todo.iid, 1207);
      expect(todo.reference, 'acme/web-checkout · !1207');
    });

    test('maps a failed pipeline to a system todo without an author', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 7,
        'project_id': 9,
        'project': {'path_with_namespace': 'platform/infra-modules'},
        'author': {'name': 'Pipeline Bot'},
        'action_name': 'build_failed',
        'target_type': 'MergeRequest',
        'target': {'iid': 96, 'title': 'Draft: Bump terraform aws provider'},
        'created_at': '2026-10-17T10:00:00.000Z',
      });

      expect(todo.action, TodoAction.pipelineFailed);
      expect(todo.authorName, isNull);
      expect(todo.reference, 'platform/infra-modules · !96');
    });

    test('maps directly_addressed on an issue', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 3,
        'project_id': 11,
        'project': {'path_with_namespace': 'acme/payments-api'},
        'author': {'name': 'Marcus Lee'},
        'action_name': 'directly_addressed',
        'target_type': 'Issue',
        'target': {'iid': 311, 'title': 'Rounding in ledger totals'},
        'created_at': '2026-10-17T10:00:00.000Z',
      });

      expect(todo.action, TodoAction.directlyAddressed);
      expect(todo.targetType, TodoTargetType.issue);
      expect(todo.reference, 'acme/payments-api · #311');
    });

    test('maps every documented action_name and keeps target_url', () {
      const cases = {
        'assigned': TodoAction.assigned,
        'review_requested': TodoAction.reviewRequested,
        'mentioned': TodoAction.mentioned,
        'build_failed': TodoAction.pipelineFailed,
        'marked': TodoAction.marked,
        'approval_required': TodoAction.approvalRequired,
        'unmergeable': TodoAction.unmergeable,
        'directly_addressed': TodoAction.directlyAddressed,
        'member_access_requested': TodoAction.memberAccessRequested,
        'review_submitted': TodoAction.reviewSubmitted,
        'review_approved': TodoAction.reviewApproved,
        'review_changes_requested': TodoAction.reviewChangesRequested,
        'ssh_key_expired': TodoAction.sshKeyExpired,
        'ssh_key_expiring_soon': TodoAction.sshKeyExpiringSoon,
        'transfer_failed': TodoAction.transferFailed,
        'merge_train_removed': TodoAction.mergeTrainRemoved,
        'okr_checkin_requested': TodoAction.okrCheckinRequested,
        'added_approver': TodoAction.addedApprover,
        'duo_pro_access_granted': TodoAction.duoProAccessGranted,
        'duo_enterprise_access_granted': TodoAction.duoEnterpriseAccessGranted,
        'duo_core_access_granted': TodoAction.duoCoreAccessGranted,
        'duo_workflow_input_required': TodoAction.duoWorkflowInputRequired,
        'orbit_access_granted': TodoAction.orbitAccessGranted,
        'something_new': TodoAction.other,
      };
      for (final entry in cases.entries) {
        final todo = GitlabTodoRepository.fromMap({
          'id': 1,
          'action_name': entry.key,
          'target_type': 'Issue',
          'target': {'title': 'x'},
          'target_url': 'https://gitlab.example.com/acme/app/-/issues/1',
          'created_at': '2026-10-17T10:00:00.000Z',
        });
        expect(todo.action, entry.value, reason: entry.key);
        expect(
          todo.targetUrl,
          'https://gitlab.example.com/acme/app/-/issues/1',
        );
      }
    });

    test('falls back to group and target filename for path and title', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 8,
        'action_name': 'mentioned',
        'target_type': 'DesignManagement::Design',
        'group': {'full_path': 'acme/platform', 'name': 'Platform'},
        'target': {'filename': 'login.png'},
        'created_at': '2026-10-17T10:00:00.000Z',
      });

      expect(todo.projectPath, 'acme/platform');
      expect(todo.title, 'login.png');
      expect(todo.targetUrl, isNull);
    });

    test('stores all API fields including nested author, project and group', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 42,
        'project_id': 17,
        'project': {
          'id': 17,
          'name': 'Web Checkout',
          'name_with_namespace': 'Acme / Web Checkout',
          'path': 'web-checkout',
          'path_with_namespace': 'acme/web-checkout',
          'description': 'Storefront',
          'created_at': '2025-01-02T03:04:05.000Z',
        },
        'group': {
          'id': 5,
          'name': 'Acme',
          'path': 'acme',
          'full_path': 'acme',
          'kind': 'group',
          'avatar_url': 'https://example.com/group.png',
          'web_url': 'https://gitlab.example.com/groups/acme',
          'parent_id': 1,
        },
        'author': {
          'id': 3,
          'name': 'Priya Nair',
          'username': 'pnair',
          'public_email': 'priya@example.com',
          'avatar_url': 'https://example.com/priya.png',
          'web_url': 'https://gitlab.example.com/pnair',
          'state': 'active',
          'locked': false,
        },
        'action_name': 'review_requested',
        'target_type': 'MergeRequest',
        'target': {
          'iid': 1207,
          'title': 'Replace deprecated Stripe SDK calls',
          'extra': 'kept',
        },
        'target_url':
            'https://gitlab.example.com/acme/web-checkout/-/merge_requests/1207',
        'body': 'Priya Nair requested your review',
        'state': 'pending',
        'created_at': '2026-10-17T10:00:00.000Z',
        'updated_at': '2026-10-17T11:00:00.000Z',
      });

      expect(todo.actionName, 'review_requested');
      expect(todo.targetTypeName, 'MergeRequest');
      expect(todo.body, 'Priya Nair requested your review');
      expect(todo.state, 'pending');
      expect(todo.updatedAt, DateTime.utc(2026, 10, 17, 11));
      expect(todo.author?.id, 3);
      expect(todo.author?.name, 'Priya Nair');
      expect(todo.author?.username, 'pnair');
      expect(todo.author?.publicEmail, 'priya@example.com');
      expect(todo.author?.avatarUrl, 'https://example.com/priya.png');
      expect(todo.author?.webUrl, 'https://gitlab.example.com/pnair');
      expect(todo.author?.state, 'active');
      expect(todo.author?.locked, isFalse);
      expect(todo.project?.id, 17);
      expect(todo.project?.name, 'Web Checkout');
      expect(todo.project?.nameWithNamespace, 'Acme / Web Checkout');
      expect(todo.project?.path, 'web-checkout');
      expect(todo.project?.pathWithNamespace, 'acme/web-checkout');
      expect(todo.project?.description, 'Storefront');
      expect(todo.project?.createdAt, DateTime.utc(2025, 1, 2, 3, 4, 5));
      expect(todo.group?.id, 5);
      expect(todo.group?.name, 'Acme');
      expect(todo.group?.path, 'acme');
      expect(todo.group?.fullPath, 'acme');
      expect(todo.group?.kind, 'group');
      expect(todo.group?.avatarUrl, 'https://example.com/group.png');
      expect(todo.group?.webUrl, 'https://gitlab.example.com/groups/acme');
      expect(todo.group?.parentId, 1);
      expect(todo.target?['extra'], 'kept');
    });

    test('falls back to the project id when the project object is missing', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 4,
        'project_id': 9,
        'action_name': 'assigned',
        'target_type': 'Issue',
        'target': {'iid': 1, 'title': 'x'},
        'created_at': '2026-10-17T10:00:00.000Z',
      });

      expect(todo.projectPath, 'project_9');
    });

    test('maps every supported GitLab target_type', () {
      const cases = {
        'Issue': TodoTargetType.issue,
        'WorkItem': TodoTargetType.workItem,
        'MergeRequest': TodoTargetType.mergeRequest,
        'Epic': TodoTargetType.epic,
        'Commit': TodoTargetType.commit,
        'DesignManagement::Design': TodoTargetType.design,
        'AlertManagement::Alert': TodoTargetType.alert,
        'Namespace': TodoTargetType.namespace,
        'Project': TodoTargetType.project,
        'Key': TodoTargetType.key,
        'WikiPage::Meta': TodoTargetType.wikiPage,
        'Vulnerability': TodoTargetType.vulnerability,
        'User': TodoTargetType.user,
        'ComplianceManagement::Projects::ComplianceViolation':
            TodoTargetType.complianceViolation,
        'Ai::DuoWorkflows::Workflow': TodoTargetType.workflow,
        'SomethingNew': TodoTargetType.other,
      };
      for (final entry in cases.entries) {
        final todo = GitlabTodoRepository.fromMap({
          'id': 1,
          'project_id': 2,
          'action_name': 'assigned',
          'target_type': entry.key,
          'target': {'title': 'x'},
          'created_at': '2026-10-17T10:00:00.000Z',
        });
        expect(todo.targetType, entry.value, reason: entry.key);
      }
    });

    test('maps a namespace todo without an iid', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 5,
        'action_name': 'mentioned',
        'target_type': 'Namespace',
        'body': 'Priya Nair mentioned you in acme',
        'target': {'full_path': 'acme', 'name': 'acme'},
        'created_at': '2026-10-17T10:00:00.000Z',
      });

      expect(todo.targetType, TodoTargetType.namespace);
      expect(todo.title, 'acme');
      expect(todo.projectPath, 'acme');
      expect(todo.iid, isNull);
      expect(todo.reference, 'acme');
      expect(todo.body, 'Priya Nair mentioned you in acme');
    });

    test('survives a missing target and project', () {
      final todo = GitlabTodoRepository.fromMap({
        'id': 6,
        'action_name': 'mentioned',
        'target_type': 'MergeRequest',
        'target': null,
        'created_at': '2026-10-17T10:00:00.000Z',
      });

      expect(todo.title, '');
      expect(todo.projectPath, isNull);
      expect(todo.reference, '');
    });
  });

  group('todoGroupFor', () {
    final now = DateTime(2026, 10, 17, 9, 41);

    test('buckets today, yesterday and older by calendar day', () {
      expect(
        todoGroupFor(DateTime(2026, 10, 17, 9), now: now),
        TodoGroup.today,
      );
      expect(
        todoGroupFor(DateTime(2026, 10, 16, 23), now: now),
        TodoGroup.yesterday,
      );
      expect(todoGroupFor(DateTime(2026, 10, 14), now: now), TodoGroup.earlier);
    });
  });

  group('initialsFor', () {
    test('uses first and last name initials', () {
      expect(initialsFor('Priya Nair'), 'PN');
      expect(initialsFor('Dana Okafor'), 'DO');
      expect(initialsFor('Marcus'), 'MA');
      expect(initialsFor('  '), '?');
    });
  });

  group('todoTimeLabel', () {
    final now = DateTime(2026, 10, 17, 9, 41);

    test('shows minutes, hours, yesterday and days', () {
      expect(todoTimeLabel(DateTime(2026, 10, 17, 9, 30), now: now), '11m');
      expect(todoTimeLabel(DateTime(2026, 10, 17, 7), now: now), '2h');
      expect(todoTimeLabel(DateTime(2026, 10, 16, 23), now: now), 'Yesterday');
      expect(todoTimeLabel(DateTime(2026, 10, 14), now: now), '3d');
    });
  });
}
