import 'package:dio/dio.dart';
import 'package:forkd/core/networking/networking_helpers.dart';
import 'package:forkd/dependency_injection.dart';
import 'package:forkd/features/auth/data/datasource/forkd_accounts.dart';
import 'package:forkd/features/dashboard/domain/repositories/todo_repository.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:logger/logger.dart';

/// Real GitLab REST API v4 backed implementation of [TodoRepository].
///
/// Resolves the active account, points the shared [Dio] at the account's
/// domain (so the auth interceptor attaches the bearer token and handles
/// 401 token refresh), then calls `GET /api/v4/todos`.
class GitlabTodoRepository implements TodoRepository {
  const GitlabTodoRepository({
    required this.accountsService,
    this._dio,
    this._logger,
  });

  final ForkdAccountsDataSource accountsService;
  final Dio? _dio;
  final Logger? _logger;

  Dio get _client => _dio ?? di<Dio>();

  static const _basePath = '/api/v4';

  @override
  Future<List<TodoEntity>> fetch({
    TodoTargetType? type,
    TodoAction? action,
  }) async {
    final account = await accountsService.getActiveAccount;
    if (account == null) {
      throw Exception('No active GitLab account. Add an account first.');
    }

    NetworkingHelpers.configureDio(domain: account.domain);
    _logger?.d('Fetching todos from ${account.domain}');

    final items =
        await NetworkingHelpers.getAllPages(_client, '$_basePath/todos', {
          'state': 'pending',
          if (type?.apiName != null) 'type': type!.apiName,
          if (action?.apiName != null) 'action': action!.apiName,
        });

    return items.map(fromMap).toList();
  }

  @override
  Future<void> markDone(int id) async {
    final account = await accountsService.getActiveAccount;
    if (account == null) {
      throw Exception('No active GitLab account. Add an account first.');
    }

    NetworkingHelpers.configureDio(domain: account.domain);
    final response = await _client.post<dynamic>(
      '$_basePath/todos/$id/mark_as_done',
    );
    _ensureOk(response);
  }

  static void _ensureOk(Response<dynamic> response) {
    if (response.statusCode == null || response.statusCode! >= 400) {
      throw Exception(
        'GitLab API error ${response.statusCode}: ${response.data}',
      );
    }
  }

  /// Maps a single GitLab todo JSON object to a domain entity.
  ///
  /// Public so the mapping can be tested without Dio/DI.
  static TodoEntity fromMap(Map<String, dynamic> item) {
    final target = _map(item['target']) ?? const <String, dynamic>{};
    final authorMap = _map(item['author']);
    final projectMap = _map(item['project']);
    final groupMap = _map(item['group']);
    final actionName = item['action_name'] as String?;
    final targetTypeName = item['target_type'] as String?;
    final action = TodoAction.fromApi(actionName);
    final targetUrl = item['target_url'] as String?;

    return TodoEntity(
      id: (item['id'] as num).toInt(),
      action: action,
      actionName: actionName,
      targetType: _mapTargetType(targetTypeName),
      targetTypeName: targetTypeName,
      title: _title(item, target),
      body: item['body'] as String?,
      state: item['state'] as String?,
      projectPath: _projectPath(item, target),
      iid: (target['iid'] as num?)?.toInt(),
      createdAt: DateTime.parse(item['created_at'] as String),
      updatedAt: _date(item['updated_at']),
      authorName: action.isSystem ? null : _string(authorMap?['name']),
      author: authorMap == null
          ? null
          : TodoAuthor(
              id: _int(authorMap['id']),
              name: _string(authorMap['name']),
              username: _string(authorMap['username']),
              publicEmail: _string(authorMap['public_email']),
              avatarUrl: _string(authorMap['avatar_url']),
              webUrl: _string(authorMap['web_url']),
              state: _string(authorMap['state']),
              locked: authorMap['locked'] as bool?,
              customAttributes: (authorMap['custom_attributes'] as List?)
                  ?.whereType<Map<Object?, Object?>>()
                  .map((e) => e.cast<String, dynamic>())
                  .toList(),
            ),
      project: projectMap == null
          ? null
          : TodoProject(
              id: _int(projectMap['id']),
              name: _string(projectMap['name']),
              nameWithNamespace: _string(projectMap['name_with_namespace']),
              path: _string(projectMap['path']),
              pathWithNamespace: _string(projectMap['path_with_namespace']),
              description: _string(projectMap['description']),
              createdAt: _date(projectMap['created_at']),
            ),
      group: groupMap == null
          ? null
          : TodoGroupInfo(
              id: _int(groupMap['id']),
              name: _string(groupMap['name']),
              path: _string(groupMap['path']),
              fullPath: _string(groupMap['full_path']),
              kind: _string(groupMap['kind']),
              avatarUrl: _string(groupMap['avatar_url']),
              webUrl: _string(groupMap['web_url']),
              parentId: _int(groupMap['parent_id']),
            ),
      target: target.isEmpty ? null : target,
      targetUrl: targetUrl == null || targetUrl.isEmpty ? null : targetUrl,
    );
  }

  static Map<String, dynamic>? _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : null;

  static String? _string(Object? value) => value is String ? value : null;

  static int? _int(Object? value) => value is num ? value.toInt() : null;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static TodoTargetType _mapTargetType(String? raw) {
    for (final type in TodoTargetType.values) {
      if (type.apiName == raw) return type;
    }
    return TodoTargetType.other;
  }

  /// Targets vary per type: issues/MRs carry `title`, namespaces/users/projects
  /// carry `name`, designs may only have `filename`, some only the todo `body`.
  static String _title(
    Map<String, dynamic> item,
    Map<String, dynamic> target,
  ) =>
      (target['title'] ??
              target['name'] ??
              target['username'] ??
              target['filename'] ??
              item['body'] ??
              '')
          as String;

  /// `project.path_with_namespace`, falling back to the group path, then the
  /// target's path/name (namespace/project/user todos), then the project id.
  static String? _projectPath(
    Map<String, dynamic> item,
    Map<String, dynamic> target,
  ) {
    final project = item['project'];
    if (project is Map && project['path_with_namespace'] is String) {
      return project['path_with_namespace'] as String;
    }
    final group = item['group'];
    if (group is Map) {
      final path = group['full_path'] ?? group['name'];
      if (path is String && path.isNotEmpty) return path;
    }
    final path = target['full_path'] ?? target['name'] ?? target['username'];
    if (path is String && path.isNotEmpty) return path;
    final id = item['project_id'];
    return id == null ? null : 'project_$id';
  }
}
