import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import '../extensions/catalog_item_kind_enum_extensions.dart';
import 'catalog_items_sheet_widget.dart';

class WorkspaceCatalogItemsSuccessComponent extends StatelessWidget {
  const WorkspaceCatalogItemsSuccessComponent({
    super.key,
    required this.kind,
    required this.catalogItems,
    required this.onAdd,
    required this.onEdit,
    required this.onOpenStock,
    this.sheetPageMaxWidth = 1200,
  });

  final CatalogItemKindEnum kind;

  final List<CatalogItemEntity> catalogItems;

  final VoidCallback onAdd;

  final ValueChanged<CatalogItemEntity> onEdit;

  final ValueChanged<CatalogItemEntity> onOpenStock;

  final double sheetPageMaxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isProduct = kind == CatalogItemKindEnum.product;

    return WorkspaceModuleScrollComponent(
      maxWidth: sheetPageMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  kind.pluralName(l10n),
                  style: theme.textTheme.titleLarge,
                ),
              ),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(kind.addLabel(l10n)),
              ),
            ],
          ),
          CatalogItemsSheetWidget(
            catalogItems: catalogItems,
            onOpen: onEdit,
            onOpenStock: isProduct ? onOpenStock : null,
          ),
        ],
      ),
    );
  }
}
