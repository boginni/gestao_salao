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
}
