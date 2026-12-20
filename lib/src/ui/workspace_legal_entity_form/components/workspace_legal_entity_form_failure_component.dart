import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/legal_entity_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';

class WorkspaceLegalEntityFormFailureComponent extends StatelessWidget {
  const WorkspaceLegalEntityFormFailureComponent({
    super.key,
    required this.failure,
    required this.onTryAgain,
  });

  final Failure failure;

  final VoidCallback onTryAgain;

  String failureText(AppLocalizations l10n) {
    return switch (failure) {
      InvalidRouteParamsFailure() => l10n.this_page_address_is_not_valid,
      LegalEntityNotFoundFailure() => l10n.this_legal_entity_was_not_found,
      WorkspaceAccessDeniedFailure() =>
        l10n.only_owners_and_administrators_can_see_the_fiscal_data,
      _ => l10n.could_not_load_this_legal_entity,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canTryAgain =
        failure is! InvalidRouteParamsFailure &&
        failure is! LegalEntityNotFoundFailure &&
        failure is! WorkspaceAccessDeniedFailure;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(failureText(l10n), textAlign: TextAlign.center),
            if (canTryAgain)
              OutlinedButton(
                onPressed: onTryAgain,
                child: Text(l10n.try_again),
              ),
          ],
        ),
      ),
    );
  }
}
