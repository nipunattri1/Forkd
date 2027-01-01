import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/dependency_injection.dart';
import 'package:forkd/features/auth/data/models/token.dart';
import 'package:forkd/features/auth/domain/entities/account_entity.dart';
import 'package:forkd/features/auth/domain/repositories/forkd_auth_repo.dart';
import 'package:forkd/features/auth/domain/repositories/gitlab_auth_repo.dart';
import 'package:forkd/features/auth/domain/usecase/add_gitlab_oauth_account_usecase.dart';
import 'package:forkd/features/auth/domain/usecase/add_gitlab_token_account_usecase.dart';
import 'package:forkd/features/auth/domain/usecase/hydrate_auth_usecase.dart';
import 'package:forkd/features/auth/domain/usecase/remove_forkd_account_usecase.dart';
import 'package:forkd/features/auth/domain/usecase/set_active_forkd_account_usecase.dart';
import 'package:forkd/features/auth/domain/usecase/sign_out_usecase.dart';
import 'package:forkd/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:forkd/features/dashboard/application/use_cases/fetch_merge_requests.dart';
import 'package:forkd/features/dashboard/application/use_cases/fetch_todos.dart';
import 'package:forkd/features/dashboard/application/use_cases/mark_todo_done.dart';
import 'package:forkd/features/dashboard/domain/entities/merge_request_entity.dart';
import 'package:forkd/features/dashboard/domain/repositories/merge_request_repository.dart';
import 'package:forkd/features/dashboard/domain/repositories/todo_repository.dart';
import 'package:forkd/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:forkd/features/dashboard/presentation/bloc/merge_requests_bloc.dart';
import 'package:forkd/features/dashboard/presentation/screens/dashbaord_screen.dart';
import 'package:forkd/features/issues/application/use_cases/fetch_issues.dart';
import 'package:forkd/features/issues/domain/entities/issue_entity.dart';
import 'package:forkd/features/issues/domain/repositories/issue_repository.dart';
import 'package:forkd/features/issues/presentation/bloc/issues_bloc.dart';
import 'package:forkd/features/pipelines/application/use_cases/fetch_pipelines.dart';
import 'package:forkd/features/pipelines/domain/entities/pipeline_entity.dart';
import 'package:forkd/features/pipelines/domain/repositories/pipeline_repository.dart';
import 'package:forkd/features/pipelines/presentation/bloc/pipelines_bloc.dart';
import 'package:forkd/features/projects/application/use_cases/fetch_projects.dart';
import 'package:forkd/features/projects/domain/entities/project_entity.dart';
import 'package:forkd/features/projects/domain/repositories/project_repository.dart';
import 'package:forkd/features/projects/domain/value_objects/project_tab.dart';
import 'package:forkd/features/projects/presentation/bloc/projects_bloc.dart';
import 'package:forkd/features/todos/domain/entities/todo_entity.dart';
import 'package:forkd/features/todos/presentation/bloc/todos_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthRepo implements ForkdAuthRepo {
  _FakeAuthRepo(this.accounts, this.active);

  List<AccountEntity> accounts;
  AccountEntity? active;

  @override
  Future<Either<Exception, void>> addAccount(
    AccountEntity account,
    TokenModel token,
  ) async {
    accounts.add(account);
    active ??= account;
    return right(null);
  }

  @override
  Future<AccountEntity?> get getActiveAccount async => active;

  @override
  Future<List<AccountEntity>> get getallAccounts async => accounts;

  @override
  Future<bool> get isLoggedIn async => active != null;

  @override
  Future<Either<Exception, void>> removeAccount(AccountEntity account) async {
    final wasActive = active?.tokenHash == account.tokenHash;
    accounts.removeWhere((item) => item.tokenHash == account.tokenHash);
    if (wasActive) active = accounts.isEmpty ? null : accounts.first;
    return right(null);
  }

  @override
  Future<Either<Exception, void>> setActiveAccount(
    AccountEntity account,
  ) async {
    active = account;
    return right(null);
  }

  @override
  Future<Either<Exception, void>> signOut() async {
    active = null;
    return right(null);
  }
}

class _UnusedGitlabAuthRepo implements GitlabAuthRepo {
  @override
  Future<Either<Exception, (AccountEntity, TokenModel)>> loginWithOAuth({
    required String domain,
    required String clientId,
  }) async => left(Exception('unused'));

  @override
  Future<Either<Exception, (AccountEntity, TokenModel)>> loginWithToken({
    required String token,
    required String domain,
  }) async => left(Exception('unused'));
}

class _FakeMergeRequestRepository implements MergeRequestRepository {
  @override
  Future<List<MergeRequestEntity>> fetch() async => [];
}

class _FakeIssueRepository implements IssueRepository {
  @override
  Future<List<IssueEntity>> fetch() async => [];

  @override
  Future<IssueEntity> fetchIssue({required int projectId, required int iid}) async => throw Exception('unused');
}

class _FakeTodoRepository implements TodoRepository {
  @override
  Future<List<TodoEntity>> fetch({
    TodoTargetType? type,
    TodoAction? action,
  }) async => [];

  @override
  Future<void> markDone(int id) async {}
}

class _FakeProjectRepository implements ProjectRepository {
  @override
  Future<int> count(ProjectTab tab) async => 0;

  @override
  Future<List<ProjectEntity>> fetch(ProjectTab tab) async => [];
}

class _FakePipelineRepository implements PipelineRepository {
  @override
  Future<List<PipelineEntity>> fetch() async => [];
}

AccountEntity _account(String username) => AccountEntity.gitlab(
  tokenHash: username,
  username: username,
  name: username,
  avatarUrl: '',
  bio: '',
  gitlabId: 1,
  accessLevel: 30,
  domain: 'gitlab.com',
  clientId: 'client',
);

void _touchProviders(WidgetTester tester) {
  tester.element(find.byType(IndexedStack).first)
    ..read<DashboardBloc>()
    ..read<MergeRequestsBloc>()
    ..read<IssuesBloc>()
    ..read<TodosBloc>()
    ..read<ProjectsBloc>()
    ..read<PipelinesBloc>();
}

void main() {
  testWidgets(
    'recreates account-scoped blocs when the active account changes',
    (tester) async {
      await di.reset();
      final logger = Logger(level: Level.off);
      final repo = _FakeAuthRepo([
        _account('priya'),
        _account('sam'),
      ], _account('priya'));
      final gitlab = _UnusedGitlabAuthRepo();
      final authBloc = AuthBloc(
        addGitlabOAuthAccountUseCase: AddGitlabOAuthAccountUseCase(
          gitlabAuthRepo: gitlab,
          forkdAuthRepo: repo,
          logger: logger,
        ),
        addGitlabTokenAccountUsecase: AddGitlabTokenAccountUsecase(
          gitlabAuthRepo: gitlab,
          forkdAuthRepo: repo,
        ),
        removeForkdAccountUseCase: RemoveForkdAccountUseCase(
          forkdAuthRepo: repo,
        ),
        signOutUseCase: SignOutUseCase(forkdAuthRepo: repo),
        hydrateAuthUseCase: HydrateAuthUseCase(forkdAuthRepo: repo),
        setActiveForkdAccountUsecase: SetActiveForkdAccountUsecase(
          forkdAuthRepo: repo,
        ),
        logger: logger,
      );
      addTearDown(() async {
        await authBloc.close();
        await di.reset();
      });

      final created = <String, int>{};
      void count(String name) => created[name] = (created[name] ?? 0) + 1;

      di
        ..registerSingleton<Logger>(logger)
        ..registerSingleton<Dio>(Dio())
        ..registerSingleton<AuthBloc>(authBloc)
        ..registerFactory<DashboardBloc>(() {
          count('dashboard');
          return DashboardBloc();
        })
        ..registerFactory<MergeRequestsBloc>(() {
          count('mergeRequests');
          return MergeRequestsBloc(
            FetchMergeRequests(_FakeMergeRequestRepository()),
          );
        })
        ..registerFactory<IssuesBloc>(() {
          count('issues');
          return IssuesBloc(FetchIssues(_FakeIssueRepository()));
        })
        ..registerFactory<TodosBloc>(() {
          count('todos');
          return TodosBloc(
            FetchTodos(_FakeTodoRepository()),
            MarkTodoDone(_FakeTodoRepository()),
          );
        })
        ..registerFactory<ProjectsBloc>(() {
          count('projects');
          return ProjectsBloc(FetchProjects(_FakeProjectRepository()));
        })
        ..registerFactory<PipelinesBloc>(() {
          count('pipelines');
          return PipelinesBloc(FetchPipelines(_FakePipelineRepository()));
        });

      await tester.pumpWidget(
        BlocProvider.value(
          value: authBloc,
          child: MaterialApp(
            theme: ForkdTheme.dark,
            home: const DashboardScreen(),
          ),
        ),
      );
      authBloc.add(const AuthEvent.hydrate());
      await tester.pumpAndSettle();
      _touchProviders(tester);
      await tester.pumpAndSettle();

      final beforeSwitch = Map<String, int>.of(created);
      expect(beforeSwitch.keys, {
        'dashboard',
        'mergeRequests',
        'issues',
        'todos',
        'projects',
        'pipelines',
      });

      authBloc.add(AuthEvent.setActiveAccount(repo.accounts[1]));
      await tester.pumpAndSettle();
      _touchProviders(tester);
      await tester.pumpAndSettle();

      for (final name in beforeSwitch.keys) {
        expect(created[name], beforeSwitch[name]! + 1);
      }
      expect(tester.takeException(), isNull);
    },
  );
}
