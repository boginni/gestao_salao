import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// A required choice among [choices], given as id to the text shown.
class InvoiceChoiceFieldWidget extends StatelessWidget {
  const InvoiceChoiceFieldWidget({
    super.key,
    required this.label,
    required this.helperText,
    required this.chosenId,
    required this.choices,
    required this.isEnabled,
    required this.onChanged,
  });

  final String label;

  final String? helperText;

  final String? chosenId;

  final Map<String, String> choices;

  final bool isEnabled;

  final ValueChanged<String?> onChanged;

  String? validateChoice(String? chosenId, AppLocalizations l10n) {
    return chosenId == null ? l10n.this_field_is_required : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$chosenId'),
      initialValue: chosenId,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, helperText: helperText),
      items: [
        for (final choice in choices.entries)
          DropdownMenuItem(
            value: choice.key,
            child: Text(choice.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: isEnabled ? onChanged : null,
      validator: (chosenId) => validateChoice(chosenId, l10n),
    );
  }
}
