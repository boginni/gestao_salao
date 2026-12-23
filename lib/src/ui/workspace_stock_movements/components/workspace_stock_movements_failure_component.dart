import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class WorkspaceStockMovementsFailureComponent extends StatelessWidget {
  const WorkspaceStockMovementsFailureComponent({
    super.key,
    required this.onTryAgain,
  });

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              l10n.could_not_load_the_stock_movements,
              textAlign: TextAlign.center,
            ),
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
