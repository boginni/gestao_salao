import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../components/prototype_tile.dart';
import '../entities/prototype_enum.dart';
import '../extensions/prototype_enum_extensions.dart';

/// The list of prototypes; each one opens on a page of its own.
class PrototypesPage extends StatelessWidget {
  const PrototypesPage({super.key, this.maxWidth = 840});

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prototypes)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  l10n.ideas_being_shaped_not_features,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),

              for (final prototype in PrototypeEnum.values)
                PrototypeTile(
                  prototype: prototype,
                  onTap: () => context.pushRoute(prototype.route()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
