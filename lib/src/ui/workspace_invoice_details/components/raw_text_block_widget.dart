import 'dart:convert';

import 'package:flutter/material.dart';

/// A titled block of raw text to read and copy: JSON indented, anything
/// else (XML, plain text) as it came.
class RawTextBlockWidget extends StatelessWidget {
  const RawTextBlockWidget({
    super.key,
    required this.title,
    required this.rawText,
    this.jsonEncoder = const JsonEncoder.withIndent('  '),
  });

  final String title;

  final String rawText;

  final JsonEncoder jsonEncoder;

  String readableText() {
    try {
      return jsonEncoder.convert(jsonDecode(rawText));
    } on FormatException catch (error) {
      return '${error.source ?? rawText}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SelectableText(
              readableText(),
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
