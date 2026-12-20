import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/member_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao/src/domain/failures/owner_member_is_protected_failure.dart';
import 'package:gestao_salao/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao/src/domain/repositories/member_repository.dart';
import 'package:gestao_salao/src/ui/workspace_members/controllers/workspace_members_controller.dart';
import 'package:gestao_salao/src/ui/workspace_members/controllers/workspace_members_store.dart';
import 'package:mocktail/mocktail.dart';

class MockMemberRepository extends Mock implements MemberRepository {}

void main() {
  late MockMemberRepository repository;
  late WorkspaceMembersStore store;
  late WorkspaceMembersController controller;

  setUp(() {
    repository = MockMemberRepository();
    store = WorkspaceMembersStore();
    controller = WorkspaceMembersController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
    );
  });

  test('given the workspace has members '
      'when init runs '
      'then the store has them', () async {
    const owner = MemberEntity(
      userId: 'owner-id',
      email: 'owner@example.com',
      role: MemberRoleEnum.owner,
    );

    when(
      () => repository.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([owner]));

    await controller.init();

    final state = store.state as WorkspaceMembersStoreSuccessState;

    expect(state.members, [owner]);
  });

  test(
    'given a worker '
    'when init runs '
    'then the store says access is denied without reporting an error',
    () async {
      when(() => repository.findByWorkspace('workspace-id')).thenAnswer(
        (_) async => const Result.failure(WorkspaceAccessDeniedFailure()),
      );

      await controller.init();

      final state = store.state as WorkspaceMembersStoreFailureState;

      expect(state.failure, isA<WorkspaceAccessDeniedFailure>());
    },
  );

  test('given the repository fails unexpectedly '
      'when init runs '
      'then the store fails and the failure is reported', () async {
    when(
      () => repository.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.failure(TestFailure()));

    await expectLater(controller.init(), throwsA(isA<TestFailure>()));
    expect(store.state, isA<WorkspaceMembersStoreFailureState>());
  });

  group('given the members are shown', () {
    const owner = MemberEntity(
      userId: 'owner-id',
      email: 'owner@example.com',
      role: MemberRoleEnum.owner,
    );
    const worker = MemberEntity(
      userId: 'worker-id',
      email: 'worker@example.com',
      role: MemberRoleEnum.worker,
    );

    setUp(() {
      store.state = WorkspaceMembersStoreState.success([owner, worker]);
    });

    test('when a worker is made admin '
        'then the list shows them as admin', () async {
      const promotedWorker = MemberEntity(
        userId: 'worker-id',
        email: 'worker@example.com',
        role: MemberRoleEnum.admin,
      );

      when(
        () => repository.changeRole(
          'workspace-id',
          memberUserId: 'worker-id',
          role: MemberRoleEnum.admin,
        ),
      ).thenAnswer((_) async => const Result.success(promotedWorker));

      await controller.changeRole(worker, MemberRoleEnum.admin);

      final state = store.state as WorkspaceMembersStoreSuccessState;

      expect(state.members, [owner, promotedWorker]);
      expect(store.changingMemberUserId, isNull);
    });

    test('when a worker is removed '
        'then the list no longer has them', () async {
      when(
        () => repository.remove('workspace-id', memberUserId: 'worker-id'),
      ).thenAnswer((_) async => const Result.success());

      await controller.remove(worker);

      final state = store.state as WorkspaceMembersStoreSuccessState;

      expect(state.members, [owner]);
    });

    test('when the owner is removed '
        'then the store says the owner is protected, without reporting an '
        'error, and the list stays', () async {
      when(
        () => repository.remove('workspace-id', memberUserId: 'owner-id'),
      ).thenAnswer(
        (_) async => const Result.failure(OwnerMemberIsProtectedFailure()),
      );

      await controller.remove(owner);

      final state = store.state as WorkspaceMembersStoreSuccessState;

      expect(store.memberChangeFailure, isA<OwnerMemberIsProtectedFailure>());
      expect(state.members, [owner, worker]);
    });

    test('when removing fails unexpectedly '
        'then the failure is shown and reported', () async {
      when(
        () => repository.remove('workspace-id', memberUserId: 'worker-id'),
      ).thenAnswer((_) async => const Result.failure(TestFailure()));

      await expectLater(controller.remove(worker), throwsA(isA<TestFailure>()));
      expect(store.memberChangeFailure, isA<TestFailure>());
      expect(store.changingMemberUserId, isNull);
    });
  });
}
