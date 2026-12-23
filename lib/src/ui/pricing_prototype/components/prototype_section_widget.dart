import 'package:flutter/material.dart';

/// A titled part of the Prototypes page: what the idea is, then its example.
class PrototypeSectionWidget extends StatelessWidget {
  const PrototypeSectionWidget({
    super.key,
    required this.title,
    required this.explanation,
    required this.children,
  });

  final String title;

  final String explanation;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        Text(
          explanation,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        ...children,
      ],
    );
  }
}
