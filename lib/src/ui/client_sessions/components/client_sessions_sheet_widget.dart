import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/session_entity.dart';
import '../../../domain/dto/entities/session_state_enum.dart';

/// A tap on a session opens it.
class ClientSessionsSheetWidget extends StatelessWidget {
  const ClientSessionsSheetWidget({
    super.key,
    required this.sessions,
    required this.onOpen,
  });

  final List<SessionEntity> sessions;

  final ValueChanged<String> onOpen;

  String stateLabel(SessionStateEnum state, AppLocalizations l10n) {
    return switch (state) {
      SessionStateEnum.scheduled => l10n.scheduled,
      SessionStateEnum.ongoing => l10n.ongoing,
      SessionStateEnum.cancelled => l10n.cancelled,
      SessionStateEnum.completed => l10n.completed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(label: l10n.date, minWidth: 120, flex: 0),
        AppSheetColumnRecord(label: l10n.status, minWidth: 120, flex: 0),
        AppSheetColumnRecord(
          label: l10n.used_items,
          minWidth: 200,
          flex: 3,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(
          label: l10n.by,
          minWidth: 180,
          flex: 2,
          hidingPriority: 2,
        ),
      ],
      rows: [
        for (final session in sessions)
          AppSheetRowRecord(
            onTap: () => onOpen(session.id),
            cells: [
              Text(localizations.formatShortDate(session.createdAt.toLocal())),
              Text(stateLabel(session.state, l10n)),
              Text(
                session.items.map((sessionItem) => sessionItem.name).join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(session.createdByEmail),
            ],
          ),
      ],
    );
  }
}
