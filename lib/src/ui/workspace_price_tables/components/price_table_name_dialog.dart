import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Asks for a price table's name; pops `true` to save what
/// [nameController] holds.
class PriceTableNameDialog extends StatelessWidget {
  const PriceTableNameDialog({
    super.key,
    required this.title,
    required this.nameController,
  });

  final String title;

  final TextEditingController nameController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(title),
      content: TextField(
        controller: nameController,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.name),
        onSubmitted: (name) => Navigator.of(context).pop(true),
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
