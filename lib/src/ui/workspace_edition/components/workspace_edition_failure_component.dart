import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/invalid_route_params_failure.dart';

class WorkspaceEditionFailureComponent extends StatelessWidget {
  const WorkspaceEditionFailureComponent({
    super.key,
    required this.failure,
    required this.onTryAgain,
  });

  final Failure failure;

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAddressInvalid = failure is InvalidRouteParamsFailure;
    final canTryAgain = !isAddressInvalid;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              isAddressInvalid
                  ? l10n.this_page_address_is_not_valid
                  : l10n.could_not_load_this_workspace,
              textAlign: TextAlign.center,
            ),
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
