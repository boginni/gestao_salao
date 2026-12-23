import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/repositories/workspace_repository.dart';
import 'package:gestao_salao/src/ui/workspace_shell/components/module_placeholder_component.dart';
import 'package:gestao_salao/src/ui/workspace_shell/components/workspace_navigation_drawer_widget.dart';
import 'package:gestao_salao/src/ui/workspace_shell/controllers/workspace_shell_controller.dart';
import 'package:gestao_salao/src/ui/workspace_shell/controllers/workspace_shell_store.dart';
import 'package:gestao_salao/src/ui/workspace_shell/entities/workspace_module_enum.dart';
import 'package:gestao_salao/src/ui/workspace_shell/pages/workspace_shell_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../material_app_testing.dart';

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

void main() {
  const downtown = WorkspaceEntity(
    id: 'downtown',
    name: 'Downtown',
    address: '100 Main Street',
  );

  Future<void> pumpShellAtWidth(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = MockWorkspaceRepository();

    when(
      () => repository.findMineById('downtown'),
    ).thenAnswer((_) async => const Result.success(downtown));

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return WorkspaceShellPage(
            controller: WorkspaceShellController(
              repository,
              store: WorkspaceShellStore(),
              workspaceId: 'downtown',
            ),
            module: WorkspaceModuleEnum.schedule,
            moduleContent: const ModulePlaceholderComponent(
              module: WorkspaceModuleEnum.schedule,
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
  }

  NavigationRail findRail(WidgetTester tester) {
    return tester.widget<NavigationRail>(find.byType(NavigationRail));
  }

  testWidgets('given a phone '
      'when the shell opens '
      'then the modules are in a drawer that starts closed', (tester) async {
    await pumpShellAtWidth(tester, 400);

    expect(find.text('Downtown'), findsOneWidget);
    expect(find.text('Schedule: coming soon'), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(WorkspaceNavigationDrawerWidget), findsNothing);
  });

  testWidgets('given a tablet '
      'when the shell opens '
      'then the modules are in a compact rail '
      'and the Menu Drawer starts closed', (tester) async {
    await pumpShellAtWidth(tester, 800);

    expect(findRail(tester).extended, isFalse);
    expect(find.byType(WorkspaceNavigationDrawerWidget), findsNothing);
  });

  testWidgets('given a tablet '
      'when the menu button is pressed '
      'then the Menu Drawer opens with its sections', (tester) async {
    await pumpShellAtWidth(tester, 800);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Menu Drawer'), findsOneWidget);
    expect(find.text('Administration'), findsOneWidget);
  });

  for (final width in [1200.0, 1600.0, 2560.0]) {
    testWidgets('given a screen $width wide '
        'when the shell opens '
        'then the modules are in a drawer that stays open', (tester) async {
      await pumpShellAtWidth(tester, width);

      expect(find.byType(WorkspaceNavigationDrawerWidget), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });
  }
}
