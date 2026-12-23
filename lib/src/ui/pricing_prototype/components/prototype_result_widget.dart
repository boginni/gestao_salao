import 'package:flutter/material.dart';

/// One worked-out number, with what it means below it.
class PrototypeResultWidget extends StatelessWidget {
  const PrototypeResultWidget({
    super.key,
    required this.result,
    this.meaning,
  });

  final String result;

  final String? meaning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meaning = this.meaning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(result, style: theme.textTheme.titleMedium),
        if (meaning != null)
          Text(
            meaning,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
