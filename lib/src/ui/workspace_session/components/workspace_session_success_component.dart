import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/session_entity.dart';
import '../../../domain/dto/entities/session_item_entity.dart';
import '../../../domain/dto/entities/session_state_enum.dart';
import '../../../domain/failures/invalid_session_params_failure.dart';
import '../controllers/workspace_session_store.dart';
import 'session_items_sheet_widget.dart';
import 'session_state_selector_widget.dart';

/// The session's header, state, notes and items; [sections] come below,
/// such as its files.
class WorkspaceSessionSuccessComponent extends StatelessWidget {
  const WorkspaceSessionSuccessComponent({
    super.key,
    required this.session,
    required this.store,
    required this.onChangeState,
    required this.onSaveObservations,
    required this.onAddItem,
    required this.onRemoveItem,
    this.sections = const [],
    this.maxWidth = 960,
  });

  final SessionEntity session;

  final WorkspaceSessionStore store;

  final ValueChanged<SessionStateEnum> onChangeState;

  final VoidCallback onSaveObservations;

  final VoidCallback onAddItem;

  final ValueChanged<SessionItemEntity> onRemoveItem;

  final List<Widget> sections;

  final double maxWidth;

  String savingFailureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      InvalidSessionParamsFailure() =>
        l10n.choose_an_item_or_type_what_was_used,
      _ => l10n.could_not_save_the_session,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final savingFailure = store.savingFailure;
    final isEnabled = store.isSaving == false;
    final createdAt = session.createdAt.toLocal();
    final createdText = l10n.created_on_x_by_y(
      localizations.formatFullDate(createdAt),
      session.createdByEmail,
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(session.clientName, style: theme.textTheme.headlineSmall),
                Text(
                  createdText,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
                SessionStateSelectorWidget(
                  sessionState: session.state,
                  isEnabled: isEnabled,
                  onChanged: onChangeState,
                ),
                if (savingFailure != null)
                  Text(
                    savingFailureText(savingFailure, l10n),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                TextField(
                  controller: store.observationsController,
                  enabled: isEnabled,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: l10n.observations,
                    helperText: l10n.such_as_the_colour_formula_or_how_it_went,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonal(
                    onPressed: isEnabled ? onSaveObservations : null,
                    child: Text(l10n.save_observations),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.used_items,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: isEnabled ? onAddItem : null,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.add_item),
                    ),
                  ],
                ),
                if (session.items.isEmpty)
                  Text(
                    l10n.nothing_used_yet,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  )
                else
                  SessionItemsSheetWidget(
                    sessionItems: session.items,
                    isEnabled: isEnabled,
                    onRemove: onRemoveItem,
                  ),
              ],
            ),

            for (final section in sections)
              Padding(
                padding: const EdgeInsets.only(top: 32),
                child: section,
              ),
          ],
        ),
      ),
    );
  }
}
