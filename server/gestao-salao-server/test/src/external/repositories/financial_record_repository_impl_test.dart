import 'package:gestao_salao_server/src/domain/dto/entities/financial_record_direction_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/financial_record_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_financial_record_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_financial_record_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/financial_record_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresFinancialRecordDatasource extends Mock
    implements PostgresFinancialRecordDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  late MockPostgresFinancialRecordDatasource datasource;
  late MockPostgresMemberDatasource members;
  late FinancialRecordRepositoryImpl repository;

  setUp(() {
    datasource = MockPostgresFinancialRecordDatasource();
    members = MockPostgresMemberDatasource();
    repository = FinancialRecordRepositoryImpl(datasource, members);

    when(
      () => members.canManageMembers(workspaceId, userId: 'admin-id'),
    ).thenAnswer((_) async => true);
    when(
      () => members.canManageMembers(workspaceId, userId: 'worker-id'),
    ).thenAnswer((_) async => false);
  });

  test('given no description, no amount or no direction '
      'when money is recorded '
      'then each is invalid before anything is saved', () async {
    const invalidParams = [
      FinancialRecordParams(
        direction: FinancialRecordDirectionEnum.incoming,
        amountCents: 1000,
        description: '  ',
      ),
      FinancialRecordParams(
        direction: FinancialRecordDirectionEnum.incoming,
        amountCents: 0,
        description: 'Venda',
      ),
      FinancialRecordParams(
        direction: null,
        amountCents: 1000,
        description: 'Venda',
      ),
    ];

    for (final params in invalidParams) {
      final result = await repository.record(
        workspaceId,
        params,
        requestedByUserId: 'admin-id',
      );

      expect(result.failure, isA<InvalidFinancialRecordParamsFailure>());
    }

    verifyZeroInteractions(datasource);
  });

  test('given a worker '
      'when they list the records '
      'then they are denied', () async {
    final result = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
  });
}
