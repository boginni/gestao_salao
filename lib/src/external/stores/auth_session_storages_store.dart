import 'package:feature_auth/feature_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps each account's session storage while the app runs. Switching
/// accounts builds the app's dependencies again, and a session that isn't
/// remembered lives only in its storage's memory: it must end when the app
/// closes, not on a switch.
class AuthSessionStoragesStore {
  final Map<String, RememberableAuthSessionDatasource> _storagesByKey = {};

  RememberableAuthSessionDatasource storageFor(
    String storageKey,
    SharedPreferencesAsync preferences,
  ) {
    return _storagesByKey.putIfAbsent(
      storageKey,
      () => RememberableAuthSessionDatasource(
        PreferencesAuthSessionDatasource(preferences, storageKey: storageKey),
      ),
    );
  }
}
