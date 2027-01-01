import 'package:forkd/features/issues/domain/value_objects/issue_filter.dart';
import 'package:meta/meta.dart';

enum IssueState {
  opened('Open'),
  closed('Closed');

  const IssueState(this.label);
  final String label;
}

enum IssueKind {
  issue('Issue'),
  incident('Incident'),
  testCase('Test case'),
  requirement('Requirement'),
  task('Task'),
  ticket('Ticket');

  const IssueKind(this.label);
  final String label;
}

@immutable
class IssueUser {
  const IssueUser({
    this.username,
    this.name,
    this.avatarUrl,
    this.webUrl,
  });

  final String? username;
  final String? name;
  final String? avatarUrl;
  final String? webUrl;

  String get displayName {
    final displayName = name?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    return username?.trim() ?? '';
  }
}

@immutable
class IssueMilestone {
  const IssueMilestone({
    this.title,
    this.state,
    this.dueDate,
    this.webUrl,
  });

  final String? title;
  final String? state;
  final DateTime? dueDate;
  final String? webUrl;
}

@immutable
class IssueEntity {
  const IssueEntity({
    required this.id,
    required this.iid,
    required this.projectPath,
    required this.title,
    required this.updatedAt,
    this.projectId,
    this.description = '',
    this.state = IssueState.opened,
    this.kind = IssueKind.issue,
    this.scopes = const {},
    this.labels = const [],
    this.author,
    this.assignees = const [],
    this.milestone,
    this.startDate,
    this.dueDate,
    this.createdAt,
    this.webUrl,
    this.confidential = false,
    this.upvotes = 0,
    this.downvotes = 0,
    this.userNotesCount = 0,
    this.taskCount = 0,
    this.taskCompletedCount = 0,
  });

  final int id;
  final int iid;
  final int? projectId;
  final String projectPath;
  final String title;
  final String description;
  final IssueState state;
  final IssueKind kind;
  final Set<IssueScope> scopes;
  final List<String> labels;
  final IssueUser? author;
  final List<IssueUser> assignees;
  final IssueMilestone? milestone;
  final DateTime? startDate;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final DateTime updatedAt;
  final String? webUrl;
  final bool confidential;
  final int upvotes;
  final int downvotes;
  final int userNotesCount;
  final int taskCount;
  final int taskCompletedCount;

  String get reference => '$projectPath#$iid';

  IssueEntity withScopes(Set<IssueScope> next) => IssueEntity(
    id: id,
    iid: iid,
    projectId: projectId,
    projectPath: projectPath,
    title: title,
    description: description,
    state: state,
    kind: kind,
    scopes: next,
    labels: labels,
    author: author,
    assignees: assignees,
    milestone: milestone,
    startDate: startDate,
    dueDate: dueDate,
    createdAt: createdAt,
    updatedAt: updatedAt,
    webUrl: webUrl,
    confidential: confidential,
    upvotes: upvotes,
    downvotes: downvotes,
    userNotesCount: userNotesCount,
    taskCount: taskCount,
    taskCompletedCount: taskCompletedCount,
  );
}
