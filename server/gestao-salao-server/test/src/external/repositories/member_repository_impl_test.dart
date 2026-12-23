import 'package:gestao_salao_server/src/domain/dto/entities/firebase_account_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/add_member_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_member_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/member_already_exists_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/owner_member_is_protected_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/firebase_account_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/member_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

class MockFirebaseAccountDatasource extends Mock
    implements FirebaseAccountDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  const adminUserId = 'admin-id';
  const newMember = MemberEntity(
    userId: 'new-user-id',
    email: 'new@example.com',
    role: MemberRoleEnum.worker,
  );
  const workerParams = AddMemberParams(
    email: ' New@Example.com ',
    role: MemberRoleEnum.worker,
  );
  const firebaseAccount = FirebaseAccountEntity(
    firebaseUid: 'firebase-uid',
    email: 'new@example.com',
  );

  late MockPostgresMemberDatasource memberDatasource;
  late MockFirebaseAccountDatasource accountDatasource;
  late MemberRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(firebaseAccount);
    registerFallbackValue(MemberRoleEnum.worker);
  });

  setUp(() {
    memberDatasource = MockPostgresMemberDatasource();
    accountDatasource = MockFirebaseAccountDatasource();
    repository = MemberRepositoryImpl(memberDatasource, accountDatasource);

    when(
      () => memberDatasource.canManageMembers(workspaceId, userId: adminUserId),
    ).thenAnswer((_) async => true);
    when(
      () => memberDatasource.insertMember(
        workspaceId,
        userId: any(named: 'userId'),
        role: any(named: 'role'),
        personName: any(named: 'personName'),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    ).thenAnswer((_) async => newMember);
  });

  test('given the person already signed in here '
      'when they are added '
      'then no account is created or emailed', () async {
    when(
      () => memberDatasource.findUserIdByEmail('new@example.com'),
    ).thenAnswer((_) async => 'new-user-id');

    final result = await repository.add(
      workspaceId,
      workerParams,
      requestedByUserId: adminUserId,
    );

    expect(result.success.member, newMember);
    expect(result.success.hasCreatedAccount, isFalse);
    verifyZeroInteractions(accountDatasource);
  });

  test('given the email has no account anywhere '
      'when it is added '
      'then an account is created, emailed and saved', () async {
    when(
      () => memberDatasource.findUserIdByEmail('new@example.com'),
    ).thenAnswer((_) async => null);
    when(
      () => accountDatasource.findByEmail('new@example.com'),
    ).thenAnswer((_) async => null);
    when(
      () => accountDatasource.create('new@example.com'),
    ).thenAnswer((_) async => firebaseAccount);
    when(
      () => accountDatasource.sendPasswordSetupEmail('new@example.com'),
    ).thenAnswer((_) async {});
    when(
      () => memberDatasource.saveKnownUser(firebaseAccount),
    ).thenAnswer((_) async => 'new-user-id');

    final result = await repository.add(
      workspaceId,
      workerParams,
      requestedByUserId: adminUserId,
    );

    expect(result.success.hasCreatedAccount, isTrue);
    verify(
      () => accountDatasource.sendPasswordSetupEmail('new@example.com'),
    ).called(1);
    verify(
      () => memberDatasource.insertMember(
        workspaceId,
        userId: 'new-user-id',
        role: MemberRoleEnum.worker,
        personName: 'new@example.com',
        changedByUserId: adminUserId,
      ),
    ).called(1);
  });

  test('given the email has a Firebase account but never signed in here '
      'when it is added '
      'then no account is created or emailed', () async {
    when(
      () => memberDatasource.findUserIdByEmail('new@example.com'),
    ).thenAnswer((_) async => null);
    when(
      () => accountDatasource.findByEmail('new@example.com'),
    ).thenAnswer((_) async => firebaseAccount);
    when(
      () => memberDatasource.saveKnownUser(firebaseAccount),
    ).thenAnswer((_) async => 'new-user-id');

    final result = await repository.add(
      workspaceId,
      workerParams,
      requestedByUserId: adminUserId,
    );

    expect(result.success.hasCreatedAccount, isFalse);
    verifyNever(() => accountDatasource.create(any()));
    verifyNever(() => accountDatasource.sendPasswordSetupEmail(any()));
  });

  test('given the person is already a member '
      'when they are added again '
      'then it fails as already existing', () async {
    when(
      () => memberDatasource.findUserIdByEmail('new@example.com'),
    ).thenAnswer((_) async => 'new-user-id');
    when(
      () => memberDatasource.insertMember(
        workspaceId,
        userId: 'new-user-id',
        role: MemberRoleEnum.worker,
        personName: 'new@example.com',
        changedByUserId: adminUserId,
      ),
    ).thenAnswer((_) async => null);

    final result = await repository.add(
      workspaceId,
      workerParams,
      requestedByUserId: adminUserId,
    );

    expect(result.failure, isA<MemberAlreadyExistsFailure>());
  });

  test('given the requester is a worker or not a member '
      'when they add someone '
      'then access is denied and nothing is looked up', () async {
    when(
      () => memberDatasource.canManageMembers(workspaceId, userId: 'worker-id'),
    ).thenAnswer((_) async => false);

    final result = await repository.add(
      workspaceId,
      workerParams,
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
    verifyNever(() => memberDatasource.findUserIdByEmail(any()));
  });

  test('given the owner role or an invalid email '
      'when someone is added '
      'then the params are rejected', () async {
    final ownerResult = await repository.add(
      workspaceId,
      const AddMemberParams(
        email: 'new@example.com',
        role: MemberRoleEnum.owner,
      ),
      requestedByUserId: adminUserId,
    );
    final invalidEmailResult = await repository.add(
      workspaceId,
      const AddMemberParams(email: 'not-an-email', role: MemberRoleEnum.admin),
      requestedByUserId: adminUserId,
    );

    expect(ownerResult.failure, isA<InvalidMemberParamsFailure>());
    expect(invalidEmailResult.failure, isA<InvalidMemberParamsFailure>());
  });

  test('given the target is the owner '
      'when an admin changes their role or removes them '
      'then both are refused and nothing changes', () async {
    when(
      () => memberDatasource.findRole(workspaceId, 'owner-id'),
    ).thenAnswer((_) async => MemberRoleEnum.owner);

    final roleResult = await repository.changeRole(
      workspaceId,
      memberUserId: 'owner-id',
      role: MemberRoleEnum.worker,
      requestedByUserId: adminUserId,
    );
    final removeResult = await repository.remove(
      workspaceId,
      memberUserId: 'owner-id',
      requestedByUserId: adminUserId,
    );

    expect(roleResult.failure, isA<OwnerMemberIsProtectedFailure>());
    expect(removeResult.failure, isA<OwnerMemberIsProtectedFailure>());
    verifyNever(
      () => memberDatasource.deleteMember(
        any(),
        userId: any(named: 'userId'),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    );
  });

  test('given a worker '
      'when an admin removes them '
      'then the membership is deleted', () async {
    when(
      () => memberDatasource.findRole(workspaceId, 'worker-id'),
    ).thenAnswer((_) async => MemberRoleEnum.worker);
    when(
      () => memberDatasource.deleteMember(
        workspaceId,
        userId: 'worker-id',
        changedByUserId: adminUserId,
      ),
    ).thenAnswer((_) async {});

    final result = await repository.remove(
      workspaceId,
      memberUserId: 'worker-id',
      requestedByUserId: adminUserId,
    );

    expect(result.isFailure, isFalse);
    verify(
      () => memberDatasource.deleteMember(
        workspaceId,
        userId: 'worker-id',
        changedByUserId: adminUserId,
      ),
    ).called(1);
  });

  test('given an invite with a name typed with spaces '
      'when it is added '
      'then the workspace keeps the trimmed name for their person', () async {
    when(
      () => memberDatasource.findUserIdByEmail('new@example.com'),
    ).thenAnswer((_) async => 'new-user-id');

    await repository.add(
      workspaceId,
      const AddMemberParams(
        email: 'new@example.com',
        role: MemberRoleEnum.worker,
        name: '  Bia Lima ',
      ),
      requestedByUserId: adminUserId,
    );

    verify(
      () => memberDatasource.insertMember(
        workspaceId,
        userId: 'new-user-id',
        role: MemberRoleEnum.worker,
        personName: 'Bia Lima',
        changedByUserId: adminUserId,
      ),
    ).called(1);
  });
}
