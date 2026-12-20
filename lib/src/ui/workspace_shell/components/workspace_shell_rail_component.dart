import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../entities/workspace_module_enum.dart';
import '../extensions/workspace_module_enum_extensions.dart';
import 'workspace_shell_app_bar.dart';

class WorkspaceShellRailComponent extends StatelessWidget {
  const WorkspaceShellRailComponent({
    super.key,
    required this.workspace,
    required this.module,
    required this.moduleContent,
    required this.isExtended,
    required this.onSelectModule,
    required this.onSwitchWorkspace,
  });

  final WorkspaceEntity workspace;

  final WorkspaceModuleEnum module;

  final Widget moduleContent;

  final bool isExtended;

  final ValueChanged<WorkspaceModuleEnum> onSelectModule;

  final VoidCallback onSwitchWorkspace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const modules = WorkspaceModuleEnum.values;

    return Scaffold(
      appBar: WorkspaceShellAppBar(
        workspace: workspace,
        onSwitchWorkspace: onSwitchWorkspace,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NavigationRail(
            extended: isExtended,
            scrollable: true,
            labelType: isExtended
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            selectedIndex: modules.indexOf(module),
            onDestinationSelected: (index) => onSelectModule(modules[index]),
            destinations: [
              for (final module in modules)
                NavigationRailDestination(
                  icon: Icon(module.icon),
                  selectedIcon: Icon(module.selectedIcon),
                  label: Text(module.labelIn(l10n)),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: moduleContent,
          ),
        ],
      ),
    );
  }
}
