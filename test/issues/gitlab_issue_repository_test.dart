import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/features/issues/data/platforms/gitlab/gitlab_issue_repository.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/value_objects/issue_filter.dart';

void main() {
  group('GitlabIssueRepository.fromMap', () {
    test('maps the detail issue payload', () {
      final issue = GitlabIssueRepository.fromMap({
        'id': 84,
        'iid': 14,
        'project_id': 4,
        'title': 'Impedit et ut et dolores',
        'description': 'Repellendus impedit et vel velit.',
        'state': 'closed',
        'type': 'INCIDENT',
        'labels': ['bug', {'name': 'priority'}],
        'author': {
          'id': 1,
          'username': 'admin',
          'name': 'Administrator',
          'avatar_url': 'https://example.com/a.png',
          'web_url': 'https://example.com/admin',
        },
        'assignees': [
          {'id': 1, 'username': 'admin', 'name': 'Administrator'},
          {'id': 2, 'username': 'priya'},
        ],
        'milestone': {
          'title': 'v1.0',
          'state': 'active',
          'due_date': '2022-11-20',
          'web_url': 'https://example.com/milestone',
        },
        'start_date': '2022-11-18',
        'due_date': '2022-11-20',
        'created_at': '2022-08-17T12:46:35.053Z',
        'updated_at': '2022-11-14T17:22:01.470Z',
        'closed_at': '2022-11-15T08:30:55.232Z',
        'confidential': true,
        'upvotes': 3,
        'downvotes': 1,
        'user_notes_count': 7,
        'task_completion_status': {'count': 5, 'completed_count': 3},
        'web_url': 'https://gitlab.example.com/acme/app/-/issues/14',
        'references': {
          'short': '#14',
          'relative': '#14',
          'full': 'acme/app#14',
        },
      });

      expect(issue.id, 84);
      expect(issue.iid, 14);
      expect(issue.projectId, 4);
      expect(issue.projectPath, 'acme/app');
      expect(issue.reference, 'acme/app#14');
      expect(issue.title, 'Impedit et ut et dolores');
      expect(issue.description, 'Repellendus impedit et vel velit.');
      expect(issue.state, IssueState.closed);
      expect(issue.kind, IssueKind.incident);
      expect(issue.labels, ['bug', 'priority']);
      expect(issue.author?.displayName, 'Administrator');
      expect(issue.assignees.map((a) => a.displayName), [
        'Administrator',
        'priya',
      ]);
      expect(issue.milestone?.title, 'v1.0');
      expect(issue.milestone?.dueDate, DateTime(2022, 11, 20));
      expect(issue.startDate, DateTime(2022, 11, 18));
      expect(issue.dueDate, DateTime(2022, 11, 20));
      expect(issue.createdAt, DateTime.utc(2022, 8, 17, 12, 46, 35, 53));
      expect(issue.updatedAt, DateTime.utc(2022, 11, 14, 17, 22, 1, 470));
      expect(issue.confidential, isTrue);
      expect(issue.upvotes, 3);
      expect(issue.downvotes, 1);
      expect(issue.userNotesCount, 7);
      expect(issue.taskCount, 5);
      expect(issue.taskCompletedCount, 3);
      expect(issue.webUrl, contains('/issues/14'));
    });

    test('falls back for missing project, labels, milestone and dates', () {
      final issue = GitlabIssueRepository.fromMap({
        'id': 7,
        'iid': 7,
        'project_id': 9,
        'title': 'Bare issue',
        'web_url': 'https://gitlab.example.com/acme/payments/-/issues/7',
        'state': 'opened',
        'type': 'UNKNOWN',
        'assignees': [null, {'id': 1}],
      });

      expect(issue.projectPath, 'acme/payments');
      expect(issue.description, '');
      expect(issue.labels, isEmpty);
      expect(issue.assignees, isEmpty);
      expect(issue.author, isNull);
      expect(issue.milestone, isNull);
      expect(issue.state, IssueState.opened);
      expect(issue.kind, IssueKind.issue);
      expect(issue.createdAt, isNull);
      expect(issue.updatedAt, DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
    });

    test('derives project path from references when web_url is absent', () {
      final issue = GitlabIssueRepository.fromMap({
        'id': 1,
        'iid': 2,
        'project_id': 3,
        'title': 'x',
        'references': {'full': 'group/sub/project#2'},
      });
      expect(issue.projectPath, 'group/sub/project');
    });
  });

  test('uses the project-scoped detail endpoint', () {
    expect(
      GitlabIssueRepository.detailPath(4, 14),
      '/api/v4/projects/4/issues/14',
    );
  });

  test('mergeScoped dedupes issues and unions their scopes', () {
    Map<String, dynamic> raw(int id) => {
      'id': id,
      'iid': id,
      'project_id': 1,
      'title': 'Issue $id',
      'references': {'full': 'acme/app#$id'},
      'updated_at': '2026-10-17T10:00:00.000Z',
    };

    final merged = GitlabIssueRepository.mergeScoped({
      IssueScope.assignedToYou: [raw(1), raw(2)],
      IssueScope.createdByYou: [raw(2), raw(3)],
    });

    expect(merged, hasLength(3));
    final two = merged.firstWhere((issue) => issue.iid == 2);
    expect(two.scopes, {
      IssueScope.assignedToYou,
      IssueScope.createdByYou,
    });
  });
}
