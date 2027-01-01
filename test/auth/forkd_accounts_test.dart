import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkd/core/services/forkd_token.dart';
import 'package:forkd/dependency_injection.dart';
import 'package:forkd/features/auth/data/datasource/forkd_accounts.dart';
import 'package:forkd/features/auth/data/models/token.dart';
import 'package:forkd/features/auth/domain/entities/account_entity.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTokenService extends ForkdTokenService {
  int _next = 0;

  @override
  Future<Either<Exception, String>> addToken(
    TokenModel token, {
    String? useHash,
  }) async => right(useHash ?? 'hash${_next++}');

  @override
  Future<Either<Exception, void>> removeToken(String tokenHash) async =>
      right(null);
}

AccountEntity _account(String username) => AccountEntity.gitlab(
  tokenHash: '',
  username: username,
  name: username,
  avatarUrl: '',
  bio: '',
  gitlabId: 1,
  accessLevel: 30,
  domain: 'gitlab.com',
  clientId: 'client',
);

TokenModel _token() => TokenModel(
  accessToken: 'token',
  refreshToken: null,
  expiresIn: null,
  createdAt: null,
);

ForkdAccountsDataSource _dataSource() =>
    ForkdAccountsDataSource(tokenService: _FakeTokenService());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    if (!di.isRegistered<Logger>()) {
      di.registerSingleton<Logger>(Logger(level: Level.off));
    }
    if (!di.isRegistered<Dio>()) {
      di.registerSingleton<Dio>(Dio());
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'adding accounts promotes the first and keeps active once signed in',
    () async {
      final dataSource = _dataSource();
      await dataSource.addAccount(_account('priya'), _token());
      var accounts = await dataSource.getallAccounts;
      expect(accounts.single.tokenHash, 'hash0');
      expect((await dataSource.getActiveAccount)?.tokenHash, 'hash0');

      await dataSource.addAccount(_account('sam'), _token());
      accounts = await dataSource.getallAccounts;
      expect(accounts.length, 2);
      expect((await dataSource.getActiveAccount)?.tokenHash, 'hash0');
    },
  );

  test('signing out clears active but keeps saved accounts', () async {
    final dataSource = _dataSource();
    await dataSource.addAccount(_account('priya'), _token());
    await dataSource.addAccount(_account('sam'), _token());

    await dataSource.signOut();

    expect(await dataSource.getActiveAccount, isNull);
    expect((await dataSource.getallAccounts).length, 2);
    expect(await dataSource.isLoggedIn, isFalse);

    await dataSource.addAccount(_account('new'), _token());
    final added = await dataSource.getActiveAccount;
    expect(switch (added) {
      GitlabAccountEntity(:final username) => username,
      _ => null,
    }, 'new');
  });

  test(
    'removing accounts promotes another or clears the last active',
    () async {
      final dataSource = _dataSource();
      await dataSource.addAccount(_account('priya'), _token());
      await dataSource.addAccount(_account('sam'), _token());
      final accounts = await dataSource.getallAccounts;
      final priya = accounts[0];
      final sam = accounts[1];

      await dataSource.removeAccount(priya);
      expect((await dataSource.getActiveAccount)?.tokenHash, sam.tokenHash);
      expect((await dataSource.getallAccounts).single.tokenHash, sam.tokenHash);
      expect(await dataSource.isLoggedIn, isTrue);

      await dataSource.removeAccount(sam);
      expect(await dataSource.getActiveAccount, isNull);
      expect(await dataSource.getallAccounts, isEmpty);
      expect(await dataSource.isLoggedIn, isFalse);
    },
  );
}
