import 'package:get_it/get_it.dart';

/// The pages' stores, kept while the account stays signed in, so a page
/// opened again shows what the user left there. Nothing disposes them; an
/// account switch drops them all, so nothing of one account reaches another.
class AppStoresDependencies {
  AppStoresDependencies();

  final GetIt stores = GetIt.asNewInstance();

  /// One [T] per [workspaceId] and [itemId]; without them, a single [T] for
  /// the app.
  T keep<T extends Object>(
    T Function() createStore, {
    String? workspaceId,
    String? itemId,
  }) {
    final storeName = '$T/${workspaceId ?? ''}/${itemId ?? ''}';
    final isStoreMissing = !stores.isRegistered<T>(instanceName: storeName);

    if (isStoreMissing) {
      stores.registerSingleton<T>(createStore(), instanceName: storeName);
    }

    return stores.get<T>(instanceName: storeName);
  }

  Future<void> reset() => stores.reset(dispose: false);
}
