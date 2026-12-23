import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../extensions/catalog_item_kind_enum_extensions.dart';

class WorkspaceCatalogItemsEmptyComponent extends StatelessWidget {
  const WorkspaceCatalogItemsEmptyComponent({
    super.key,
    required this.kind,
    required this.onRegister,
  });

  final CatalogItemKindEnum kind;

  final VoidCallback onRegister;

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
            Text(kind.noneRegisteredText(l10n), textAlign: TextAlign.center),
            FilledButton.icon(
              onPressed: onRegister,
              icon: const Icon(Icons.add),
              label: Text(kind.registerLabel(l10n)),
            ),
          ],
        ),
      ),
    );
  }
}
