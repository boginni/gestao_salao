import 'package:flutter/material.dart';

/// One effect: its name, where it could go in the app, then the effect.
class AnimationPrototypeSectionWidget extends StatelessWidget {
  const AnimationPrototypeSectionWidget({
    super.key,
    required this.title,
    required this.explanation,
    required this.child,
  });

  final String title;

  final String explanation;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        Text(
          explanation,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
