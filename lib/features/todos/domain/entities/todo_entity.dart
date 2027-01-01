import 'package:meta/meta.dart';

/// What a todo points at — picks the reference prefix and display label.
/// [apiName] is GitLab's `target_type` / `type` filter value.
enum TodoTargetType {
  issue('Issue', 'Issue', '#'),
  workItem('Work item', 'WorkItem', '#'),
  mergeRequest('Merge request', 'MergeRequest', '!'),
  epic('Epic', 'Epic', '&'),
  commit('Commit', 'Commit'),
  design('Design', 'DesignManagement::Design'),
  alert('Alert', 'AlertManagement::Alert'),
  namespace('Namespace', 'Namespace'),
  project('Project', 'Project'),
  key('Key', 'Key'),
  wikiPage('Wiki page', 'WikiPage::Meta'),
  vulnerability('Vulnerability', 'Vulnerability'),
  user('User', 'User'),
  complianceViolation(
    'Compliance violation',
    'ComplianceManagement::Projects::ComplianceViolation',
  ),
  workflow('AI workflow', 'Ai::DuoWorkflows::Workflow'),
  other('Other');

  const TodoTargetType(this.label, [this.apiName, this.mark]);
  final String label;
  final String? apiName;
  final String? mark;
}

/// A GitLab todo action; [label] is the tail of the actor line, [filterLabel]
/// is the short name used in filter chips and [apiName] is GitLab's
/// `action_name` / `action` filter value.
enum TodoAction {
  assigned('assigned you', 'Assigned', 'assigned'),
  reviewRequested(
    'requested your review',
    'Review requested',
    'review_requested',
  ),
  mentioned('mentioned you', 'Mentioned', 'mentioned'),
  approvalRequired(
    'set you as an approver',
    'Approval required',
    'approval_required',
  ),
  pipelineFailed('Pipeline failed', 'Pipeline failed', 'build_failed'),
  marked('marked you', 'Marked', 'marked'),
  unmergeable('could not be merged', 'Unmergeable', 'unmergeable'),
  directlyAddressed(
    'directly addressed you',
    'Directly addressed',
    'directly_addressed',
  ),
  memberAccessRequested(
    'requested member access',
    'Member access requested',
    'member_access_requested',
  ),
  reviewSubmitted('submitted a review', 'Review submitted', 'review_submitted'),
  reviewApproved(
    'approved your merge request',
    'Review approved',
    'review_approved',
  ),
  reviewChangesRequested(
    'requested changes',
    'Changes requested',
    'review_changes_requested',
  ),
  sshKeyExpired('SSH key expired', 'SSH key expired', 'ssh_key_expired'),
  sshKeyExpiringSoon(
    'SSH key expiring soon',
    'SSH key expiring soon',
    'ssh_key_expiring_soon',
  ),
  transferFailed(
    'project transfer failed',
    'Transfer failed',
    'transfer_failed',
  ),
  mergeTrainRemoved(
    'removed from the merge train',
    'Merge train removed',
    'merge_train_removed',
  ),
  okrCheckinRequested(
    'requested an OKR check-in',
    'OKR check-in requested',
    'okr_checkin_requested',
  ),
  addedApprover('added you as an approver', 'Added approver', 'added_approver'),
  duoProAccessGranted(
    'granted Duo Pro access',
    'Duo Pro access',
    'duo_pro_access_granted',
  ),
  duoEnterpriseAccessGranted(
    'granted Duo Enterprise access',
    'Duo Enterprise access',
    'duo_enterprise_access_granted',
  ),
  duoCoreAccessGranted(
    'granted Duo Core access',
    'Duo Core access',
    'duo_core_access_granted',
  ),
  duoWorkflowInputRequired(
    'Duo workflow needs input',
    'Duo workflow input',
    'duo_workflow_input_required',
  ),
  orbitAccessGranted(
    'granted Orbit access',
    'Orbit access',
    'orbit_access_granted',
  ),
  other('updated', 'Other');

  const TodoAction(this.label, this.filterLabel, [this.apiName]);
  final String label;
  final String filterLabel;
  final String? apiName;

  /// Failure/expiry todos render without an author, in the danger colour.
  bool get isSystem => switch (this) {
    pipelineFailed ||
    sshKeyExpired ||
    sshKeyExpiringSoon ||
    transferFailed ||
    mergeTrainRemoved => true,
    _ => false,
  };

  static TodoAction fromApi(String? raw) {
    for (final action in values) {
      if (action != other && action.apiName == raw) return action;
    }
    return other;
  }
}

@immutable
class TodoAuthor {
  const TodoAuthor({
    this.id,
    this.name,
    this.username,
    this.publicEmail,
    this.avatarUrl,
    this.webUrl,
    this.state,
    this.locked,
    this.customAttributes,
  });

  final int? id;
  final String? name;
  final String? username;
  final String? publicEmail;
  final String? avatarUrl;
  final String? webUrl;
  final String? state;
  final bool? locked;
  final List<Map<String, dynamic>>? customAttributes;
}

@immutable
class TodoProject {
  const TodoProject({
    this.id,
    this.name,
    this.nameWithNamespace,
    this.path,
    this.pathWithNamespace,
    this.description,
    this.createdAt,
  });

  final int? id;
  final String? name;
  final String? nameWithNamespace;
  final String? path;
  final String? pathWithNamespace;
  final String? description;
  final DateTime? createdAt;
}

@immutable
class TodoGroupInfo {
  const TodoGroupInfo({
    this.id,
    this.name,
    this.path,
    this.fullPath,
    this.kind,
    this.avatarUrl,
    this.webUrl,
    this.parentId,
  });

  final int? id;
  final String? name;
  final String? path;
  final String? fullPath;
  final String? kind;
  final String? avatarUrl;
  final String? webUrl;
  final int? parentId;
}

@immutable
class TodoEntity {
  const TodoEntity({
    required this.id,
    required this.action,
    required this.targetType,
    required this.title,
    required this.projectPath,
    required this.iid,
    required this.createdAt,
    this.actionName,
    this.targetTypeName,
    this.authorName,
    this.author,
    this.project,
    this.group,
    this.target,
    this.targetUrl,
    this.body,
    this.state,
    this.updatedAt,
  });

  final int id;
  final TodoAction action;
  final TodoTargetType targetType;
  final String title;
  final String? projectPath;
  final int? iid;
  final DateTime createdAt;

  /// Raw API strings, kept so unknown/new server values don't lose data.
  final String? actionName;
  final String? targetTypeName;

  /// Null for system todos (e.g. a failed pipeline).
  final String? authorName;
  final TodoAuthor? author;
  final TodoProject? project;
  final TodoGroupInfo? group;

  /// Raw `target` payload, whose shape varies by target type.
  final Map<String, dynamic>? target;

  /// GitLab web URL of the todo's target, if the API returned one.
  final String? targetUrl;

  /// Raw todo message from GitLab (`body`), when the API returned one.
  final String? body;

  final String? state;
  final DateTime? updatedAt;

  /// e.g. `acme/web-checkout · !1207` or just `acme/web-checkout` for targets
  /// without an iid.
  String get reference {
    final path = projectPath;
    final mark = targetType.mark;
    final number = mark != null && iid != null ? '$mark$iid' : null;
    return [?path, ?number].join(' · ');
  }
}
