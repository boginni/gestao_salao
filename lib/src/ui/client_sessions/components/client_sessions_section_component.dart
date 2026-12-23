import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../controllers/client_sessions_store.dart';
import 'client_sessions_sheet_widget.dart';

/// The client page's history: their sessions, without its own scroll.
class ClientSessionsSectionComponent extends StatelessWidget {
  const ClientSessionsSectionComponent({
    super.key,
    required this.store,
    required this.onCreate,
    required this.onOpen,
    required this.onTryAgain,
  });

  final ClientSessionsStore store;

  final VoidCallback onCreate;

  final ValueChanged<String> onOpen;

  final VoidCallback onTryAgain;

  String failureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      WorkspaceAccessDeniedFailure() =>
        l10n.you_are_not_a_member_of_this_workspace,
      _ => l10n.could_not_load_the_sessions,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final creationFailure = store.creationFailure;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    l10n.history,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: store.isCreating ? null : onCreate,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.new_session),
                ),
              ],
            ),
            if (creationFailure != null)
              Text(
                failureText(creationFailure, l10n),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            switch (store.state) {
              ClientSessionsStoreInitialState() => const SizedBox.shrink(),
              ClientSessionsStoreLoadingState() => const Center(
                child: CircularProgressIndicator(),
              ),
              ClientSessionsStoreSuccessState(:final sessions)
                  when sessions.isEmpty =>
                Text(
                  l10n.no_sessions_yet,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ClientSessionsStoreSuccessState(:final sessions) =>
                ClientSessionsSheetWidget(sessions: sessions, onOpen: onOpen),
              ClientSessionsStoreFailureState(:final failure) => Row(
                spacing: 8,
                children: [
                  Expanded(child: Text(failureText(failure, l10n))),
                  TextButton(
                    onPressed: onTryAgain,
                    child: Text(l10n.try_again),
                  ),
                ],
              ),
            },
          ],
        );
      },
    );
  }
}
