import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/ui/app/app_routes.dart';
import 'package:gestao_salao/src/ui/app/controllers/app_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockSettings extends Mock implements Settings {}

class MockAuthSessionRepository extends Mock implements AuthSessionRepository {}

void main() {
  const ana = AuthUserEntity(id: 'ana-id', email: 'ana@example.com');
  const bia = AuthUserEntity(id: 'bia-id', email: 'bia@example.com');

  late AuthAccountsRepositoryImpl accounts;
  late MockSettings settings;
  late MockAuthSessionRepository authSession;
  late int restartCount;

  setUp(() {
    var createdAccountCount = 0;
    accounts = AuthAccountsRepositoryImpl(
      InMemoryAuthSessionDatasource(),
      newAccountId: () => 'account-${++createdAccountCount}',
    );
    settings = MockSettings();
    authSession = MockAuthSessionRepository();
    restartCount = 0;

    when(settings.flush).thenAnswer((_) async => const Result.success());
  });

  Future<AppController> controllerForActiveAccount() async {
    final activeAccountId = (await accounts.load()).success.activeAccountId;

    return AppController(
      settings,
      authSession,
      accounts,
      appRoutes: AppRoutes(authSession),
      activeAccountId: activeAccountId,
      restartApp: () async => restartCount++,
    );
  }

  test('given a new account '
      'when Ana signs in '
      'then the account remembers Ana and nothing restarts', () async {
    final controller = await controllerForActiveAccount();

    await controller.updateActiveAccount(ana);

    expect((await accounts.load()).success.activeAccount.email, ana.email);
    expect(restartCount, 0);
  });

  test('given an account nobody signed in to '
      'when the session says nobody is signed in '
      'then nothing is removed and nothing restarts', () async {
    final controller = await controllerForActiveAccount();

    await controller.updateActiveAccount(null);

    expect((await accounts.load()).success.accounts, hasLength(1));
    expect(restartCount, 0);
  });

  test('given Ana and Bia saved, with Bia active '
      'when Bia signs out '
      'then Bia is removed, Ana is active and the app restarts', () async {
    await (await controllerForActiveAccount()).updateActiveAccount(ana);
    await accounts.addAccount();
    final biaController = await controllerForActiveAccount();
    await biaController.updateActiveAccount(bia);

    await biaController.updateActiveAccount(null);

    final remaining = (await accounts.load()).success;

    expect(remaining.accounts.single.email, ana.email);
    expect(remaining.activeAccount.email, ana.email);
    expect(restartCount, 1);
  });

  test('given Ana is signed in '
      'when an account is added '
      'then a new account is active and the app restarts', () async {
    final controller = await controllerForActiveAccount();
    await controller.updateActiveAccount(ana);

    await controller.addAccount();

    final saved = (await accounts.load()).success;

    expect(saved.accounts, hasLength(2));
    expect(saved.activeAccount.hasUser, isFalse);
    expect(restartCount, 1);
  });
}
