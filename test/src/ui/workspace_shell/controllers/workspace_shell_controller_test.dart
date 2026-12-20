import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/repositories/workspace_repository.dart';
import 'package:gestao_salao/src/ui/workspace_shell/controllers/workspace_shell_controller.dart';
import 'package:gestao_salao/src/ui/workspace_shell/controllers/workspace_shell_store.dart';
import 'package:gestao_salao/src/ui/workspace_shell/entities/workspace_module_enum.dart';
import 'package:gestao_salao/src/ui/workspace_shell/workspace_shell_route.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

void main() {
  const downtown = WorkspaceEntity(
    id: 'downtown',
    name: 'Downtown',
    address: '100 Main Street',
  );

  late MockWorkspaceRepository repository;
  late WorkspaceShellStore store;

  setUp(() {
    repository = MockWorkspaceRepository();
    store = WorkspaceShellStore();
  });

  WorkspaceShellController buildController({required String? workspaceId}) {
    return WorkspaceShellController(
      repository,
      store: store,
      workspaceId: workspaceId,
    );
  }

  test('given a route without a workspace id '
      'when init runs '
      'then the state is an InvalidRouteParamsFailure', () async {
    await buildController(workspaceId: null).init();

    final state = store.state as WorkspaceShellStoreFailureState;

    expect(state.failure, isA<InvalidRouteParamsFailure>());
    verifyNever(() => repository.findMineById(any()));
  });

  test('given a valid route '
      'when init runs '
      'then the state is success with the workspace', () async {
    when(
      () => repository.findMineById('downtown'),
    ).thenAnswer((_) async => const Result.success(downtown));

    await buildController(workspaceId: 'downtown').init();

    final state = store.state as WorkspaceShellStoreSuccessState;

    expect(state.workspace, downtown);
  });

  test('given the workspace is already shown, as kept between visits, '
      'when init runs again '
      'then it is never replaced by loading', () async {
    const renamedDowntown = WorkspaceEntity(
      id: 'downtown',
      name: 'Downtown 2',
      address: '',
    );
    final shownStates = <WorkspaceShellStoreState>[];

    store.state = WorkspaceShellStoreState.success(downtown);
    store.addListener(() => shownStates.add(store.state));

    when(
      () => repository.findMineById('downtown'),
    ).thenAnswer((_) async => const Result.success(renamedDowntown));

    await buildController(workspaceId: 'downtown').init();

    expect(shownStates, hasLength(1));
    expect(
      (store.state as WorkspaceShellStoreSuccessState).workspace,
      renamedDowntown,
    );
  });

  test('given the repository fails '
      'when init runs '
      'then the state is failure and the error is thrown', () async {
    when(
      () => repository.findMineById('downtown'),
    ).thenAnswer((_) async => const Result.failure(TestFailure()));

    await expectLater(
      buildController(workspaceId: 'downtown').init(),
      throwsA(isA<TestFailure>()),
    );

    expect(store.state, isA<WorkspaceShellStoreFailureState>());
  });

  test('given a route '
      'when it is turned into a path and parsed back '
      'then it keeps the workspace and module', () {
    final route = WorkspaceShellRoute(
      workspaceId: 'downtown',
      module: WorkspaceModuleEnum.financial,
    );
    final routeConfig = WorkspaceShellRouteConfig(
      module: WorkspaceModuleEnum.financial,
    );
    final parsedRoute =
        routeConfig.getRouteFromParams({'workspaceId': 'downtown'})
            as WorkspaceShellRoute;

    expect(route.toPath(), '/workspaces/downtown/financial');
    expect(routeConfig.fullPath, '/workspaces/:workspaceId/financial');
    expect(parsedRoute.toPath(), route.toPath());
  });
}
