import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/entities/measure_type_enum.dart';
import '../controllers/workspace_session_store.dart';

/// Picks a catalog item or types free text, with an optional amount and
/// whether it leaves stock. Pops `true` to add.
class AddSessionItemDialog extends StatelessWidget {
  const AddSessionItemDialog({
    super.key,
    required this.store,
    required this.catalogItems,
  });

  final WorkspaceSessionStore store;

  final List<CatalogItemEntity> catalogItems;

  String measureLabel(MeasureTypeEnum measure, AppLocalizations l10n) {
    return switch (measure) {
      MeasureTypeEnum.unit => l10n.units,
      MeasureTypeEnum.milliliter => l10n.milliliters_ml,
      MeasureTypeEnum.gram => l10n.grams_g,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final chosenItems = catalogItems.where(
          (catalogItem) => catalogItem.id == store.newItemCatalogItemId,
        );
        final chosenItem = chosenItems.isEmpty ? null : chosenItems.first;
        final isFreeText = chosenItem == null;
        final isProduct = chosenItem?.kind == CatalogItemKindEnum.product;
        final measure = chosenItem?.measure ?? MeasureTypeEnum.unit;

        return AlertDialog(
          title: Text(l10n.add_item),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: store.newItemCatalogItemId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.item),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(l10n.something_not_in_the_catalog),
                      ),

                      for (final catalogItem in catalogItems)
                        DropdownMenuItem(
                          value: catalogItem.id,
                          child: Text(catalogItem.name),
                        ),
                    ],
                    onChanged: (catalogItemId) {
                      store.newItemCatalogItemId = catalogItemId ?? '';
                      store.isNewItemTakenFromStock = false;
                    },
                  ),
                  if (isFreeText)
                    TextField(
                      controller: store.newItemNameController,
                      decoration: InputDecoration(
                        labelText: l10n.what_was_used,
                        helperText:
                            l10n.such_as_toner_7_1_brought_by_the_client,
                      ),
                    ),
                  TextField(
                    controller: store.newItemQuantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.amount_used_optional,
                      helperText: isFreeText
                          ? null
                          : l10n.in_x(measureLabel(measure, l10n)),
                    ),
                  ),
                  if (isProduct)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: store.isNewItemTakenFromStock,
                      title: Text(l10n.take_it_out_of_stock),
                      onChanged: (isChecked) =>
                          store.isNewItemTakenFromStock = isChecked ?? false,
                    ),
                  TextField(
                    controller: store.newItemObservationsController,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.observations_optional,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.add),
            ),
          ],
        );
      },
    );
  }
}
