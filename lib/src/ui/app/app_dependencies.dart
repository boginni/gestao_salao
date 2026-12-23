import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:feature_auth_firebase/feature_auth_firebase.dart';
import 'package:get_it/get_it.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/session_repository.dart';
import '../../external/datasources/session_datasource.dart';
import '../../external/repositories/session_repository_impl.dart';
import '../../domain/repositories/file_picker_repository.dart';
import '../../domain/repositories/file_repository.dart';
import '../../external/datasources/bucket_upload_datasource.dart';
import '../../external/datasources/file_datasource.dart';
import '../../external/datasources/file_picker_datasource.dart';
import '../../external/repositories/file_picker_repository_impl.dart';
import '../../external/repositories/file_repository_impl.dart';
import '../../domain/environment_settings.dart';
import '../../domain/repositories/financial_record_repository.dart';
import '../../external/datasources/financial_record_datasource.dart';
import '../../external/repositories/financial_record_repository_impl.dart';
import '../../domain/repositories/price_table_repository.dart';
import '../../domain/repositories/stock_movement_repository.dart';
import '../../external/datasources/price_table_datasource.dart';
import '../../external/datasources/stock_movement_datasource.dart';
import '../../external/repositories/price_table_repository_impl.dart';
import '../../external/repositories/stock_movement_repository_impl.dart';
import '../../domain/repositories/member_repository.dart';
import '../../external/repositories/legal_entity_repository_impl.dart';
import '../../external/datasources/legal_entity_datasource.dart';
import '../../domain/repositories/legal_entity_repository.dart';
import '../../domain/repositories/client_repository.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../../external/datasources/invoice_datasource.dart';
import '../../external/repositories/invoice_repository_impl.dart';
import '../../domain/repositories/catalog_item_repository.dart';
import '../../external/datasources/client_datasource.dart';
import '../../external/datasources/catalog_item_datasource.dart';
import '../../external/repositories/client_repository_impl.dart';
import '../../external/repositories/catalog_item_repository_impl.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../../external/datasources/member_datasource.dart';
import '../../external/datasources/workspace_datasource.dart';
import '../../external/firebase/firebase_options.dart';
import '../../external/interceptors/auth_token_interceptor.dart';
import '../../external/interceptors/dio_failure_handling_interceptor.dart';
import '../../external/repositories/member_repository_impl.dart';
import '../../external/repositories/workspace_repository_impl.dart';
import '../../external/stores/auth_session_storages_store.dart';
import 'app_stores_dependencies.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  /// Where routes keep their stores; see [AppStoresDependencies].
  static final stores = AppStoresDependencies();

  /// Outlives [restart], like the app's process.
  static final _sessionStorages = AuthSessionStoragesStore();

  /// The saved accounts load first: the auth is created for the active one,
  /// with its own Firebase app and session storage.
  static Future<void> init() async {
    const environment = EnvironmentSettings();

    _app.registerFactory<AuthAccountsRepository>(
      () => AuthAccountsRepositoryImpl(
        PreferencesAuthSessionDatasource(
          SharedPreferencesAsync(),
          storageKey: 'auth_accounts',
        ),
      ),
    );

    final accountsResult = await _app.get<AuthAccountsRepository>().load();

    if (accountsResult.isFailure) {
      accountsResult.failure.throwError();
    }

    final activeAccountId = accountsResult.success.activeAccountId;

    final firebaseApp = environment.usesSandboxAuth
        ? null
        : await initializeFirebaseApp(
            () => DefaultFirebaseOptions.currentPlatform,
            name: activeAccountId,
            emulatorHost: environment.authEmulatorHost,
          );

    _registerAll(
      _app,
      environment: environment,
      firebaseApp: firebaseApp,
      activeAccountId: activeAccountId,
    );
  }

  /// `Settings` and `AuthAdapter` are singletons: they hold the values waiting
  /// to be saved, and the session's stream and token refresh.
  static void _registerAll(
    GetIt i, {
    required EnvironmentSettings environment,
    required FirebaseApp? firebaseApp,
    required String activeAccountId,
  }) {
    i.registerSingleton(environment);

    i.registerFactory<SettingsDatasource>(() {
      final preferences = SharedPreferencesAsync();

      return JsonTextSettingsDatasource(
        readText: () => preferences.getString('settings'),
        writeText: (text) => preferences.setString('settings', text),
      );
    });

    i.registerLazySingleton(
      () => Settings(i.get(), plugins: const [AppearanceSettings()]),
    );

    i.registerLazySingleton<AuthAdapter>(
      environment.usesSandboxAuth
          ? () => _withoutGuestAccess(_createSandboxAuth(activeAccountId))
          : () => _withoutGuestAccess(
              _createFirebaseAuth(environment, firebaseApp, activeAccountId),
            ),
    );

    i.registerLazySingleton(() {
      final dio = Dio();

      dio.interceptors.addAll([
        DioFailureHandlingInterceptor(environment),
        AuthTokenInterceptor(i.get<AuthAdapter>().session),
      ]);

      return dio;
    });

    i.registerFactory(() => WorkspaceDatasource(i.get()));

    i.registerFactory(() => MemberDatasource(i.get()));

    i.registerFactory<MemberRepository>(
      () => MemberRepositoryImpl(i.get()),
    );

    i.registerFactory(() => LegalEntityDatasource(i.get()));

    i.registerFactory<LegalEntityRepository>(
      () => LegalEntityRepositoryImpl(i.get()),
    );

    i.registerFactory(() => ClientDatasource(i.get()));

    i.registerFactory<ClientRepository>(() => ClientRepositoryImpl(i.get()));

    i.registerFactory(() => CatalogItemDatasource(i.get()));

    i.registerFactory<CatalogItemRepository>(
      () => CatalogItemRepositoryImpl(i.get()),
    );

    i.registerFactory(() => PriceTableDatasource(i.get()));

    i.registerFactory<PriceTableRepository>(
      () => PriceTableRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory(() => StockMovementDatasource(i.get()));

    i.registerFactory<StockMovementRepository>(
      () => StockMovementRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory(() => FinancialRecordDatasource(i.get()));

    i.registerFactory<FinancialRecordRepository>(
      () => FinancialRecordRepositoryImpl(i.get()),
    );

    i.registerFactory(() => SessionDatasource(i.get()));

    i.registerFactory<SessionRepository>(
      () => SessionRepositoryImpl(i.get()),
    );

    i.registerFactory(() => FileDatasource(i.get()));

    i.registerFactory(() => BucketUploadDatasource(Dio()));

    i.registerFactory<FileRepository>(
      () => FileRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory(() => const FilePickerDatasource());

    i.registerFactory<FilePickerRepository>(
      () => FilePickerRepositoryImpl(i.get()),
    );

    i.registerFactory(() => InvoiceDatasource(i.get()));

    i.registerFactory<InvoiceRepository>(() => InvoiceRepositoryImpl(i.get()));

    i.registerFactory<WorkspaceRepository>(
      () => WorkspaceRepositoryImpl(i.get()),
    );
  }

  /// A workspace's data belongs to a person the server knows, so there are no
  /// guest accounts.
  static AuthAdapter _withoutGuestAccess(AuthAdapter adapter) {
    return AuthAdapter(
      session: adapter.session,
      emailPassword: adapter.emailPassword,
      passwordRecovery: adapter.passwordRecovery,
      emailVerification: adapter.emailVerification,
      oneTimeCode: adapter.oneTimeCode,
      provider: adapter.provider,
      profile: adapter.profile,
      passwordChange: adapter.passwordChange,
      rememberSession: adapter.rememberSession,
      isDebugMode: adapter.isDebugMode,
    );
  }

  /// Accounts are shared, like a server's; each saved account has its own
  /// session.
  static AuthAdapter _createSandboxAuth(String activeAccountId) {
    final preferences = SharedPreferencesAsync();
    final sessionStorage = _sessionStorages.storageFor(
      'sandbox_auth_session_$activeAccountId',
      preferences,
    );

    final sandboxAuth = createSandboxAuthAdapter(
      sessionStorage,
      SandboxAuthDatasource(
        SandboxAccountsDatasource(
          PreferencesAuthSessionDatasource(
            preferences,
            storageKey: 'sandbox_auth_accounts',
          ),
        ),
        verifiesEmailOnSignUp: true,
        responseDelay: const Duration(milliseconds: 500),
        store: SandboxAuthStore(),
      ),
    );

    return sandboxAuth.copyWith(rememberSession: sessionStorage);
  }

  /// On Linux [firebaseApp] is `null` and the adapter uses Firebase's REST
  /// API, with `FIREBASE_API_KEY`. Only there does it offer "Remember me":
  /// `feature_auth_firebase` doesn't support it over FlutterFire yet.
  static AuthAdapter _createFirebaseAuth(
    EnvironmentSettings environment,
    FirebaseApp? firebaseApp,
    String activeAccountId,
  ) {
    return createFirebaseAuthAdapter(
      Dio(),
      _sessionStorages.storageFor(
        'feature_auth_session_$activeAccountId',
        SharedPreferencesAsync(),
      ),
      settings: FirebaseAuthSettingsEntity(
        apiKey: environment.firebaseApiKey,
        emulatorHost: environment.authEmulatorHost,
      ),
      firebaseApp: firebaseApp,
    );
  }

  static Future<void> restart() async {
    await stores.reset();
    await _app.reset();
  }

  static T get<T extends Object>({
    dynamic param1,
    dynamic param2,
    String? instanceName,
    Type? type,
  }) => _app.get();

  static void registerSingleton<T extends Object>(T instance) {
    _app.registerSingleton(instance);
  }
}
