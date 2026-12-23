import 'package:flutter/material.dart';

/// One field of a financial record: its label above its value.
class FinancialRecordFieldWidget extends StatelessWidget {
  const FinancialRecordFieldWidget({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;

  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          label,
          style: textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: textTheme.bodyLarge),
      ],
    );
  }
}
