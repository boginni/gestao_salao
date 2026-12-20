import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/workspace_access_denied_failure.dart';

class WorkspaceLegalEntitiesFailureComponent extends StatelessWidget {
  const WorkspaceLegalEntitiesFailureComponent({
    super.key,
    required this.failure,
    required this.onTryAgain,
  });

  final Failure failure;

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAccessDenied = failure is WorkspaceAccessDeniedFailure;
    final canTryAgain = !isAccessDenied;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              isAccessDenied
                  ? l10n.only_owners_and_administrators_can_see_the_fiscal_data
                  : l10n.could_not_load_the_legal_entities,
              textAlign: TextAlign.center,
            ),
            if (canTryAgain)
              FilledButton(
                onPressed: onTryAgain,
                child: Text(l10n.try_again),
              ),
          ],
        ),
      ),
    );
  }
}
