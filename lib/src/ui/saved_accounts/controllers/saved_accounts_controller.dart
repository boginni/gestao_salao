import 'package:feature_auth/feature_auth.dart';

import '../../app/controllers/app_controller.dart';
import 'saved_accounts_store.dart';

class SavedAccountsController {
  const SavedAccountsController(
    this.accounts, {
    required this.store,
    required this.appController,
  });

  final AuthAccountsRepository accounts;

  final SavedAccountsStore store;

  final AppController appController;

  Future<void> init() async {
    if (store.state is SavedAccountsStoreInitialState) {
      await loadAccounts();
    }
  }

  Future<void> loadAccounts() async {
    final result = await accounts.load();

    if (result.isFailure) {
      store.state = SavedAccountsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = SavedAccountsStoreState.success(result.success);
  }

  Future<void> switchTo(AuthAccountEntity account) async {
    store.isSwitching = true;
    await appController.switchAccount(account.id);
  }

  Future<void> addAccount() async {
    store.isSwitching = true;
    await appController.addAccount();
  }
}
