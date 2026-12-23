import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/dto/entities/stock_movement_direction_enum.dart';
import '../controllers/workspace_product_stock_store.dart';

/// Records products coming in or going out.
class StockMovementFormComponent extends StatelessWidget {
  const StockMovementFormComponent({
    super.key,
    required this.store,
    required this.onRecord,
  });

  final WorkspaceProductStockStore store;

  final VoidCallback onRecord;

  String? validateQuantity(String? typedQuantity, AppLocalizations l10n) {
    final quantity = int.tryParse(typedQuantity?.trim() ?? '');
    final isQuantityAboveZero = quantity != null && quantity > 0;

    return isQuantityAboveZero ? null : l10n.type_a_whole_number_above_0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: store.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              SegmentedButton<StockMovementDirectionEnum>(
                segments: [
                  ButtonSegment(
                    value: StockMovementDirectionEnum.incoming,
                    icon: const Icon(Icons.south_west),
                    label: Text(l10n.came_in),
                  ),
                  ButtonSegment(
                    value: StockMovementDirectionEnum.outgoing,
                    icon: const Icon(Icons.north_east),
                    label: Text(l10n.went_out),
                  ),
                ],
                selected: {store.direction},
                onSelectionChanged: store.isSaving
                    ? null
                    : (directions) => store.direction = directions.first,
              ),
              TextFormField(
                controller: store.quantityController,
                enabled: !store.isSaving,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l10n.quantity),
                validator: (quantity) => validateQuantity(quantity, l10n),
              ),
              TextFormField(
                controller: store.reasonController,
                enabled: !store.isSaving,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.reason_optional,
                  helperText: l10n.such_as_a_purchase_a_sale_or_a_loss,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: store.isSaving ? null : onRecord,
                  child: Text(l10n.record_movement),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
