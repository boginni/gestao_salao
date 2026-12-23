import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../extensions/catalog_item_kind_enum_extensions.dart';

class WorkspaceCatalogItemsFailureComponent extends StatelessWidget {
  const WorkspaceCatalogItemsFailureComponent({
    super.key,
    required this.kind,
    required this.onTryAgain,
  });

  final CatalogItemKindEnum kind;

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
            Text(kind.couldNotLoadText(l10n), textAlign: TextAlign.center),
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
