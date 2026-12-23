import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Asks for an item's price in one table; pops `true` to save what
/// [priceController] holds.
class ItemPriceDialog extends StatelessWidget {
  const ItemPriceDialog({
    super.key,
    required this.itemName,
    required this.priceTableName,
    required this.priceController,
  });

  final String itemName;

  final String priceTableName;

  final TextEditingController priceController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(itemName),
      content: TextField(
        controller: priceController,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l10n.price,
          prefixText: r'R$ ',
          helperText: priceTableName,
        ),
        onSubmitted: (price) => Navigator.of(context).pop(true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
