import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/saved_accounts_controller.dart';
import '../controllers/saved_accounts_store.dart';
import 'saved_accounts_list_component.dart';

/// The accounts saved on this device, to switch between them. Shows nothing
/// when there is no other account and [showsAddAccount] is false.
class SavedAccountsView extends StatefulWidget {
  const SavedAccountsView({
    super.key,
    required this.controller,
    required this.showsAddAccount,
    this.padding = EdgeInsets.zero,
  });

  final SavedAccountsController controller;

  final bool showsAddAccount;

  /// Around the list, only when there is something to show.
  final EdgeInsetsGeometry padding;

  @override
  State<SavedAccountsView> createState() => _SavedAccountsViewState();
}

class _SavedAccountsViewState extends State<SavedAccountsView> {
  SavedAccountsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        final store = controller.store;

        return switch (store.state) {
          SavedAccountsStoreInitialState() => const SizedBox.shrink(),
          SavedAccountsStoreFailureState() => Padding(
            padding: widget.padding,
            child: Text(context.l10n.could_not_load_the_saved_accounts),
          ),
          SavedAccountsStoreSuccessState(:final accounts) =>
            SavedAccountsListComponent(
              accounts: accounts,
              isSwitching: store.isSwitching,
              showsAddAccount: widget.showsAddAccount,
              onSwitch: controller.switchTo,
              onAddAccount: controller.addAccount,
              padding: widget.padding,
            ),
        };
      },
    );
  }
}
