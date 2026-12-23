import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/financial_record_direction_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/financial_record_entity.dart';
import 'package:gestao_salao/src/domain/failures/financial_record_not_found_failure.dart';
import 'package:gestao_salao/src/external/datasources/financial_record_datasource.dart';
import 'package:gestao_salao/src/external/repositories/financial_record_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockFinancialRecordDatasource extends Mock
    implements FinancialRecordDatasource {}

void main() {
  final rent = FinancialRecordEntity(
    id: 'rent-id',
    direction: FinancialRecordDirectionEnum.outgoing,
    amountCents: 250000,
    description: 'Aluguel',
    occurredAt: DateTime.utc(2026, 12, 1),
    createdByEmail: 'owner@example.com',
    invoiceId: '',
    invoiceNumber: '',
  );
  late MockFinancialRecordDatasource datasource;
  late FinancialRecordRepositoryImpl repository;

  setUp(() {
    datasource = MockFinancialRecordDatasource();
    repository = FinancialRecordRepositoryImpl(datasource);
    when(
      () => datasource.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => [rent]);
  });

  test('given the workspace has the rent record '
      'when it is looked up by its id '
      'then it is returned', () async {
    final result = await repository.findById('workspace-id', 'rent-id');

    expect(result.success, same(rent));
  });

  test('given no record has that id '
      'when it is looked up '
      'then it fails as not found', () async {
    final result = await repository.findById('workspace-id', 'other-id');

    expect(result.failure, isA<FinancialRecordNotFoundFailure>());
  });
}
