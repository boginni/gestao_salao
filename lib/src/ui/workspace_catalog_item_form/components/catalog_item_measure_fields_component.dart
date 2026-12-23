import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/measure_type_enum.dart';
import '../controllers/workspace_catalog_item_form_store.dart';

class CatalogItemMeasureFieldsComponent extends StatelessWidget {
  const CatalogItemMeasureFieldsComponent({
    super.key,
    required this.store,
    required this.isEnabled,
  });

  final WorkspaceCatalogItemFormStore store;

  final bool isEnabled;

  String? validateContentAmount(String? contentAmount, AppLocalizations l10n) {
    final parsedAmount = int.tryParse((contentAmount ?? '').trim()) ?? 0;

    return parsedAmount > 0 ? null : l10n.enter_a_whole_number_above_0;
  }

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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(
          child: DropdownButtonFormField<MeasureTypeEnum>(
            initialValue: store.measure,
            decoration: InputDecoration(labelText: l10n.counted_in),
            items: [
              for (final measure in MeasureTypeEnum.values)
                DropdownMenuItem(
                  value: measure,
                  child: Text(measureLabel(measure, l10n)),
                ),
            ],
            onChanged: isEnabled
                ? (measure) => store.measure = measure ?? MeasureTypeEnum.unit
                : null,
          ),
        ),
        Expanded(
          child: TextFormField(
            controller: store.contentAmountController,
            enabled: isEnabled,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.amount_per_package,
              helperText: l10n.such_as_1000_for_a_1000_ml_bottle,
            ),
            validator: (contentAmount) =>
                validateContentAmount(contentAmount, l10n),
          ),
        ),
      ],
    );
  }
}
