import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/invalid_route_params_failure.dart';

class WorkspaceShellFailureComponent extends StatelessWidget {
  const WorkspaceShellFailureComponent({
    super.key,
    required this.failure,
    required this.onSwitchWorkspace,
  });

  final Failure failure;

  final VoidCallback onSwitchWorkspace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (failure) {
      InvalidRouteParamsFailure() => l10n.this_page_address_is_not_valid,
      _ => l10n.could_not_load_this_workspace,
    };

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(message, textAlign: TextAlign.center),
              FilledButton(
                onPressed: onSwitchWorkspace,
                child: Text(l10n.switch_workspace),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
