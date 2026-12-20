import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../entities/workspace_module_enum.dart';
import '../extensions/workspace_module_enum_extensions.dart';

class WorkspaceNavigationDrawerWidget extends StatelessWidget {
  const WorkspaceNavigationDrawerWidget({
    super.key,
    required this.workspace,
    required this.selectedModule,
    required this.onSelectModule,
  });

  final WorkspaceEntity workspace;

  final WorkspaceModuleEnum selectedModule;

  final ValueChanged<WorkspaceModuleEnum> onSelectModule;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    const modules = WorkspaceModuleEnum.values;

    return NavigationDrawer(
      selectedIndex: modules.indexOf(selectedModule),
      onDestinationSelected: (index) => onSelectModule(modules[index]),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 16, 16),
          child: Text(
            workspace.name,
            style: textTheme.titleSmall,
          ),
        ),

        for (final module in modules) ...[
          if (module == WorkspaceModuleEnum.account)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 28, vertical: 8),
              child: Divider(),
            ),
          NavigationDrawerDestination(
            icon: Icon(module.icon),
            selectedIcon: Icon(module.selectedIcon),
            label: Text(module.labelIn(l10n)),
          ),
        ],
      ],
    );
  }
}
