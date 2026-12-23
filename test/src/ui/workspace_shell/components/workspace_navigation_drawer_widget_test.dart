import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/ui/workspace_shell/components/workspace_navigation_drawer_widget.dart';
import 'package:gestao_salao/src/ui/workspace_shell/entities/workspace_module_enum.dart';

import '../../../../material_app_testing.dart';

void main() {
  testWidgets('given the drawer '
      'when Account, Admin and Settings are tapped '
      'then each is the one opened', (tester) async {
    final openedModules = <WorkspaceModuleEnum>[];

    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return Scaffold(
            body: WorkspaceNavigationDrawerWidget(
              workspace: const WorkspaceEntity(
                id: 'workspace-id',
                name: 'Downtown',
                address: '',
              ),
              selectedModule: WorkspaceModuleEnum.dashboard,
              onSelectModule: openedModules.add,
              expandedModuleGroups: const {},
              onModuleGroupExpansionChanged: (group, {required isExpanded}) {},
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('Account'));
    await tester.tap(find.text('Admin'));
    await tester.tap(find.text('Settings'));

    expect(openedModules, [
      WorkspaceModuleEnum.account,
      WorkspaceModuleEnum.admin,
      WorkspaceModuleEnum.settings,
    ]);
  });

  testWidgets('given the drawer with Catalog closed '
      'when Catalog and then Price tables are tapped '
      'then the group opens and Price tables is the one opened', (
    tester,
  ) async {
    final openedModules = <WorkspaceModuleEnum>[];
    final expansions = <bool>[];

    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return Scaffold(
            body: WorkspaceNavigationDrawerWidget(
              workspace: const WorkspaceEntity(
                id: 'workspace-id',
                name: 'Downtown',
                address: '',
              ),
              selectedModule: WorkspaceModuleEnum.dashboard,
              onSelectModule: openedModules.add,
              expandedModuleGroups: const {},
              onModuleGroupExpansionChanged: (group, {required isExpanded}) {
                expansions.add(isExpanded);
              },
            ),
          );
        },
      ),
    );

    expect(find.text('Price tables'), findsNothing);

    await tester.tap(find.text('Catalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price tables'));

    expect(expansions, [true]);
    expect(openedModules, [WorkspaceModuleEnum.priceTables]);
  });

  testWidgets('given Products is the module shown '
      'when the drawer opens '
      'then Catalog is open with Products in it', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return Scaffold(
            body: WorkspaceNavigationDrawerWidget(
              workspace: const WorkspaceEntity(
                id: 'workspace-id',
                name: 'Downtown',
                address: '',
              ),
              selectedModule: WorkspaceModuleEnum.products,
              onSelectModule: (module) {},
              expandedModuleGroups: const {},
              onModuleGroupExpansionChanged: (group, {required isExpanded}) {},
            ),
          );
        },
      ),
    );

    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
  });
}
