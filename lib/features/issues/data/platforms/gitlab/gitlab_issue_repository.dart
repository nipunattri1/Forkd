import 'package:dio/dio.dart';
import 'package:forkd/core/networking/networking_helpers.dart';
import 'package:forkd/dependency_injection.dart';
import 'package:forkd/features/auth/data/datasource/forkd_accounts.dart';
import 'package:forkd/features/auth/domain/entities/account_entity.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/repositories/issue_repository.dart';
import 'package:forkd/features/issues/domain/value_objects/issue_filter.dart';
import 'package:logger/logger.dart';

/// GitLab REST API v4 backed implementation of [IssueRepository].
class GitlabIssueRepository implements IssueRepository {
  const GitlabIssueRepository({
    required this.accountsService,
    this._dio,
    this._logger,
  });

  final ForkdAccountsDataSource accountsService;
  final Dio? _dio;
  final Logger? _logger;

  Dio get _client => _dio ?? di<Dio>();

  static const _basePath = '/api/v4';

  static String detailPath(int projectId, int iid) =>
      '$_basePath/projects/$projectId/issues/$iid';

  @override
  Future<List<IssueEntity>> fetch() async {
    final account = await accountsService.getActiveAccount;
    if (account is! GitlabAccountEntity) {
      throw Exception('No active GitLab account. Add an account first.');
    }

    NetworkingHelpers.configureDio(domain: account.domain);
    _logger?.d('Fetching issues from ${account.domain}');

    final byScope = <IssueScope, List<Map<String, dynamic>>>{};
    for (final scope in IssueScope.values) {
      byScope[scope] = await NetworkingHelpers.getAllPages(
        _client,
        '$_basePath/issues',
        {'scope': scope.apiName, 'state': 'all'},
      );
    }
    return mergeScoped(byScope);
  }

  @override
  Future<IssueEntity> fetchIssue({
    required int projectId,
    required int iid,
  }) async {
    final account = await accountsService.getActiveAccount;
    if (account is! GitlabAccountEntity) {
      throw Exception('No active GitLab account. Add an account first.');
    }

    NetworkingHelpers.configureDio(domain: account.domain);
    _logger?.d('Fetching issue $projectId#$iid from ${account.domain}');

    final response = await _client.get<dynamic>(detailPath(projectId, iid));
    final status = response.statusCode ?? 0;
    if (status >= 400) {
      throw Exception('GitLab API error $status: ${response.data}');
    }
    final data = response.data;
    if (data is! Map) {
      throw Exception('GitLab API error: unexpected response $data');
    }
    return fromMap(data.cast<String, dynamic>());
  }

  /// Merges per-scope API results, keeping one entity per issue with every
  /// scope it matched.
  static List<IssueEntity> mergeScoped(
    Map<IssueScope, List<Map<String, dynamic>>> byScope,
  ) {
    final entityByKey = <String, IssueEntity>{};
    final scopesByKey = <String, Set<IssueScope>>{};
    for (final MapEntry(key: scope, value: raws) in byScope.entries) {
      for (final raw in raws) {
        final entity = fromMap(raw);
        final key = '${entity.projectPath}#${entity.iid}';
        entityByKey[key] = entity;
        scopesByKey.putIfAbsent(key, () => {}).add(scope);
      }
    }
    return [
      for (final MapEntry(:key, :value) in entityByKey.entries)
        value.withScopes(scopesByKey[key]!),
    ];
  }

  /// Maps a GitLab issue JSON object to a domain entity.
  static IssueEntity fromMap(
    Map<String, dynamic> item, {
    Set<IssueScope> scopes = const {},
  }) {
    final projectId = _int(item['project_id']);
    final taskStatus = _map(item['task_completion_status']);
    final author = _user(item['author']);
    final milestone = _map(item['milestone']);

    return IssueEntity(
      id: _int(item['id']) ?? _int(item['iid']) ?? 0,
      iid: _int(item['iid']) ?? _int(item['id']) ?? 0,
      projectId: projectId,
      projectPath: _projectPath(item, projectId),
      title: _string(item['title']) ?? '',
      description: _string(item['description']) ?? '',
      state: _state(item['state']),
      kind: _kind(item['type'] ?? item['issue_type']),
      scopes: scopes,
      labels: _labels(item['labels']),
      author: author,
      assignees: [
        for (final raw in (item['assignees'] as List?) ?? const [])
          ?_user(raw),
      ],
      milestone: milestone == null
          ? null
          : IssueMilestone(
              title: _string(milestone['title']),
              state: _string(milestone['state']),
              dueDate: _date(milestone['due_date']),
              webUrl: _string(milestone['web_url']),
            ),
      startDate: _date(item['start_date']),
      dueDate: _date(item['due_date']),
      createdAt: _date(item['created_at']),
      updatedAt:
          _date(item['updated_at']) ??
          _date(item['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      webUrl: _string(item['web_url']),
      confidential: item['confidential'] == true,
      upvotes: _int(item['upvotes']) ?? 0,
      downvotes: _int(item['downvotes']) ?? 0,
      userNotesCount: _int(item['user_notes_count']) ?? 0,
      taskCount: _int(taskStatus?['count']) ?? 0,
      taskCompletedCount: _int(taskStatus?['completed_count']) ?? 0,
    );
  }

  static IssueState _state(Object? raw) =>
      raw == 'closed' ? IssueState.closed : IssueState.opened;

  static IssueKind _kind(Object? raw) => switch (raw?.toString().toLowerCase()) {
    'incident' => IssueKind.incident,
    'test_case' => IssueKind.testCase,
    'requirement' => IssueKind.requirement,
    'task' => IssueKind.task,
    'ticket' => IssueKind.ticket,
    _ => IssueKind.issue,
  };

  static List<String> _labels(Object? raw) {
    if (raw is! List) return const [];
    final labels = <String>[];
    for (final rawLabel in raw) {
      final name = rawLabel is Map
          ? _string(rawLabel['name'])
          : _string(rawLabel);
      if (name != null && name.isNotEmpty) labels.add(name);
    }
    return labels;
  }

  static IssueUser? _user(Object? raw) {
    final map = _map(raw);
    if (map == null) return null;
    final username = _string(map['username']);
    final name = _string(map['name']);
    if (username == null && name == null) return null;
    return IssueUser(
      username: username,
      name: name,
      avatarUrl: _string(map['avatar_url']),
      webUrl: _string(map['web_url']),
    );
  }

  static String _projectPath(Map<String, dynamic> item, int? projectId) {
    final project = _map(item['project']);
    final nested = _string(project?['path_with_namespace']);
    if (nested != null && nested.isNotEmpty) return nested;

    final references = _map(item['references']);
    final full = _string(references?['full']);
    if (full != null && full.isNotEmpty) {
      final marker = full.indexOf(RegExp('[#!]'));
      final path = marker > 0 ? full.substring(0, marker) : full;
      if (path.isNotEmpty) return path;
    }

    final webUrl = _string(item['web_url']);
    if (webUrl != null && webUrl.isNotEmpty) {
      final uri = Uri.tryParse(webUrl);
      final segments = uri?.pathSegments ?? const <String>[];
      final marker = segments.indexWhere(
        (segment) => segment == '-' && segments.length > 1,
      );
      final issueMarker = segments.indexOf('issues');
      final end = marker >= 0
          ? marker
          : issueMarker >= 0
          ? issueMarker
          : segments.length;
      if (end > 0) return segments.sublist(0, end).join('/');
    }

    return 'project_${projectId ?? item['id'] ?? item['iid'] ?? 'unknown'}';
  }

  static Map<String, dynamic>? _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : null;

  static String? _string(Object? value) => value is String ? value : null;

  static int? _int(Object? value) => value is num ? value.toInt() : null;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
