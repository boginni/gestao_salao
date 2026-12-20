import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/external/stores/auth_session_storages_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('given a session that is not remembered '
      'when the same account asks for its storage again, as after a switch '
      'then the session is still there, though nothing was saved', () async {
    final store = AuthSessionStoragesStore();
    final preferences = SharedPreferencesAsync();
    final firstStorage = store.storageFor('session_ana', preferences);

    await firstStorage.setRemembering(false);
    await firstStorage.write('ana-session');

    final storageAfterSwitch = store.storageFor('session_ana', preferences);

    expect(await storageAfterSwitch.read(), 'ana-session');
    expect(await preferences.getString('session_ana'), isNull);
  });
}
