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
import 'package:forkd/features/auth/presentation/screens/you_screen.dart';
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
  Future<Either<Exception, void>> signOut() async {
    active = null;
    return right(null);
  }

  @override
  Future<Either<Exception, void>> setActiveAccount(
    AccountEntity account,
  ) async {
    active = account;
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

AccountEntity _account({required String username, required String name}) =>
    AccountEntity.gitlab(
      tokenHash: username,
      username: username,
      name: name,
      avatarUrl: '',
      bio: '',
      gitlabId: 1,
      accessLevel: 30,
      domain: 'gitlab.com',
      clientId: 'client',
    );

AuthBloc _bloc(_FakeAuthRepo repo) {
  final gitlab = _UnusedGitlabAuthRepo();
  final logger = Logger(level: Level.off);
  return AuthBloc(
    addGitlabOAuthAccountUseCase: AddGitlabOAuthAccountUseCase(
      gitlabAuthRepo: gitlab,
      forkdAuthRepo: repo,
      logger: logger,
    ),
    addGitlabTokenAccountUsecase: AddGitlabTokenAccountUsecase(
      gitlabAuthRepo: gitlab,
      forkdAuthRepo: repo,
    ),
    removeForkdAccountUseCase: RemoveForkdAccountUseCase(forkdAuthRepo: repo),
    signOutUseCase: SignOutUseCase(forkdAuthRepo: repo),
    hydrateAuthUseCase: HydrateAuthUseCase(forkdAuthRepo: repo),
    setActiveForkdAccountUsecase: SetActiveForkdAccountUsecase(
      forkdAuthRepo: repo,
    ),
    logger: logger,
  );
}

void main() {
  setUpAll(() {
    if (!di.isRegistered<Logger>()) {
      di.registerSingleton<Logger>(Logger(level: Level.off));
    }
    if (!di.isRegistered<Dio>()) {
      di.registerSingleton<Dio>(Dio());
    }
  });

  final priya = _account(username: 'priya.nair', name: 'Priya Nair');
  final sam = _account(username: 'sam.rivera', name: 'Sam Rivera');

  Future<void> pumpYou(
    WidgetTester tester,
    _FakeAuthRepo repo,
    AuthBloc bloc,
  ) async {
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(theme: ForkdTheme.dark, home: const YouScreen()),
      ),
    );
    bloc.add(const AuthEvent.hydrate());
    await tester.pumpAndSettle();
  }

  testWidgets('shows the active account and saved accounts', (tester) async {
    final repo = _FakeAuthRepo([priya, sam], priya);
    final bloc = _bloc(repo);
    addTearDown(bloc.close);

    await pumpYou(tester, repo, bloc);

    expect(find.text('Priya Nair'), findsNWidgets(2));
    expect(find.text('@priya.nair'), findsOneWidget);
    expect(find.text('GitLab · gitlab.com'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Sam Rivera'), findsOneWidget);
    expect(find.byTooltip('Remove Priya Nair'), findsOneWidget);
    expect(find.byTooltip('Remove Sam Rivera'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches the active account when a row is tapped', (
    tester,
  ) async {
    final repo = _FakeAuthRepo([priya, sam], priya);
    final bloc = _bloc(repo);
    addTearDown(bloc.close);

    await pumpYou(tester, repo, bloc);
    await tester.tap(find.text('Sam Rivera'));
    await tester.pumpAndSettle();

    expect(repo.active?.tokenHash, 'sam.rivera');
    expect(find.text('Sam Rivera'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the add-account sheet', (tester) async {
    final repo = _FakeAuthRepo([priya, sam], priya);
    final bloc = _bloc(repo);
    addTearDown(bloc.close);

    await pumpYou(tester, repo, bloc);
    await tester.tap(find.text('Add account'));
    await tester.pumpAndSettle();
    expect(find.text('Gitlab'), findsOneWidget);

    await tester.tap(find.text('Gitlab'));
    await tester.pumpAndSettle();
    expect(find.text('Add token'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signs out after confirmation while keeping saved accounts', (
    tester,
  ) async {
    final repo = _FakeAuthRepo([priya, sam], priya);
    final bloc = _bloc(repo);
    addTearDown(bloc.close);

    await pumpYou(tester, repo, bloc);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(repo.active, isNull);
    expect(repo.accounts.map((a) => a.tokenHash), ['priya.nair', 'sam.rivera']);
    expect(find.text('Active'), findsNothing);
    expect(find.text('Priya Nair'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the last account clears the active account', (
    tester,
  ) async {
    final repo = _FakeAuthRepo([priya], priya);
    final bloc = _bloc(repo);
    addTearDown(bloc.close);

    await pumpYou(tester, repo, bloc);
    await tester.tap(find.byTooltip('Remove Priya Nair'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(repo.accounts, isEmpty);
    expect(repo.active, isNull);
    expect(find.text('No accounts yet'), findsOneWidget);
    expect(find.text('Priya Nair'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removes an account after confirmation', (tester) async {
    final repo = _FakeAuthRepo([priya, sam], priya);
    final bloc = _bloc(repo);
    addTearDown(bloc.close);

    await pumpYou(tester, repo, bloc);
    await tester.tap(find.byTooltip('Remove Priya Nair'));
    await tester.pumpAndSettle();

    expect(find.text('Remove account?'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(repo.accounts.map((a) => a.tokenHash), ['sam.rivera']);
    expect(repo.active?.tokenHash, 'sam.rivera');
    expect(find.text('Priya Nair'), findsNothing);
    expect(find.text('Sam Rivera'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
