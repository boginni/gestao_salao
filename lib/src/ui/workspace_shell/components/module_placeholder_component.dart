import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/workspace_module_enum.dart';
import '../extensions/workspace_module_enum_extensions.dart';

class ModulePlaceholderComponent extends StatelessWidget {
  const ModulePlaceholderComponent({
    super.key,
    required this.module,
  });

  final WorkspaceModuleEnum module;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Icon(
            module.icon,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          Text(
            l10n.x_coming_soon(module.labelIn(l10n)),
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
