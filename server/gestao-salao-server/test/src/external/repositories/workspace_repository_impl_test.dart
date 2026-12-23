import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/update_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_name_is_empty_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_invoice_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/workspace_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresWorkspaceDatasource extends Mock
    implements PostgresWorkspaceDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

class MockPostgresInvoiceDatasource extends Mock
    implements PostgresInvoiceDatasource {}

void main() {
  const workspaceId = 'workspace-id';

  late MockPostgresWorkspaceDatasource workspaceDatasource;
  late MockPostgresMemberDatasource memberDatasource;
  late MockPostgresInvoiceDatasource invoiceDatasource;
  late WorkspaceRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const UpdateWorkspaceParams(name: '', address: ''));
  });

  setUp(() {
    workspaceDatasource = MockPostgresWorkspaceDatasource();
    memberDatasource = MockPostgresMemberDatasource();
    invoiceDatasource = MockPostgresInvoiceDatasource();
    when(
      () => invoiceDatasource.existsInWorkspace(any()),
    ).thenAnswer((_) async => false);
    repository = WorkspaceRepositoryImpl(
      workspaceDatasource,
      memberDatasource,
      invoiceDatasource,
    );
  });

  test('given an admin '
      'when they delete the workspace '
      'then it is refused, as only the owner may', () async {
    when(
      () => memberDatasource.findRole(workspaceId, 'admin-id'),
    ).thenAnswer((_) async => MemberRoleEnum.admin);

    final result = await repository.delete(
      workspaceId,
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
    verifyNever(() => workspaceDatasource.delete(any()));
  });

  test('given the owner '
      'when they delete the workspace '
      'then it is deleted', () async {
    when(
      () => memberDatasource.findRole(workspaceId, 'owner-id'),
    ).thenAnswer((_) async => MemberRoleEnum.owner);
    when(
      () => workspaceDatasource.delete(workspaceId),
    ).thenAnswer((_) async {});

    final result = await repository.delete(
      workspaceId,
      requestedByUserId: 'owner-id',
    );

    expect(result.isFailure, isFalse);
    verify(() => workspaceDatasource.delete(workspaceId)).called(1);
  });

  test('given an admin and a name with spaces around it '
      'when they rename the workspace '
      'then the datasource receives it trimmed', () async {
    when(
      () => memberDatasource.canManageMembers(workspaceId, userId: 'admin-id'),
    ).thenAnswer((_) async => true);
    when(
      () => workspaceDatasource.update(
        workspaceId,
        any(),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    ).thenAnswer(
      (_) async => const WorkspaceEntity(
        id: workspaceId,
        name: 'Downtown',
        address: '',
      ),
    );

    await repository.update(
      workspaceId,
      const UpdateWorkspaceParams(name: '  Downtown ', address: ''),
      requestedByUserId: 'admin-id',
    );

    final sentParams =
        verify(
              () => workspaceDatasource.update(
                workspaceId,
                captureAny(),
                changedByUserId: 'admin-id',
              ),
            ).captured.single
            as UpdateWorkspaceParams;

    expect(sentParams.name, 'Downtown');
  });

  test('given an empty name '
      'when the workspace is renamed '
      'then it is refused before anything is looked up', () async {
    final result = await repository.update(
      workspaceId,
      const UpdateWorkspaceParams(name: '  ', address: ''),
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<WorkspaceNameIsEmptyFailure>());
    verifyZeroInteractions(memberDatasource);
  });
}
