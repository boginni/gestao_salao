import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/session_state_enum.dart';

class SessionStateSelectorWidget extends StatelessWidget {
  const SessionStateSelectorWidget({
    super.key,
    required this.sessionState,
    required this.isEnabled,
    required this.onChanged,
  });

  final SessionStateEnum sessionState;

  final bool isEnabled;

  final ValueChanged<SessionStateEnum> onChanged;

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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<SessionStateEnum>(
        showSelectedIcon: false,
        segments: [
          for (final state in SessionStateEnum.values)
            ButtonSegment(value: state, label: Text(stateLabel(state, l10n))),
        ],
        selected: {sessionState},
        onSelectionChanged: isEnabled
            ? (selectedStates) => onChanged(selectedStates.single)
            : null,
      ),
    );
  }
}
