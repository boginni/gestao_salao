import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/financial_record_direction_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/financial_record_entity.dart';
import 'package:gestao_salao/src/domain/failures/financial_record_not_found_failure.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/repositories/financial_record_repository.dart';
import 'package:gestao_salao/src/ui/workspace_financial_record_details/controllers/workspace_financial_record_details_controller.dart';
import 'package:gestao_salao/src/ui/workspace_financial_record_details/controllers/workspace_financial_record_details_store.dart';
import 'package:mocktail/mocktail.dart';

class MockFinancialRecordRepository extends Mock
    implements FinancialRecordRepository {}

void main() {
  final sale = FinancialRecordEntity(
    id: 'sale-id',
    direction: FinancialRecordDirectionEnum.incoming,
    amountCents: 8000,
    description: 'Corte',
    occurredAt: DateTime.utc(2026, 12, 1),
    createdByEmail: 'owner@example.com',
    invoiceId: 'invoice-id',
    invoiceNumber: '1-7',
  );
  late MockFinancialRecordRepository repository;
  late WorkspaceFinancialRecordDetailsStore store;

  setUp(() {
    repository = MockFinancialRecordRepository();
    store = WorkspaceFinancialRecordDetailsStore();
  });

  tearDown(() => store.dispose());

  WorkspaceFinancialRecordDetailsController controllerFor(String? recordId) {
    return WorkspaceFinancialRecordDetailsController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
      recordId: recordId,
    );
  }

  test('given a route without a record id '
      'when the page opens '
      'then the store fails as an invalid address', () async {
    await controllerFor(null).init();

    final state =
        store.state as WorkspaceFinancialRecordDetailsStoreFailureState;
    expect(state.failure, isA<InvalidRouteParamsFailure>());
  });

  test('given the record exists '
      'when the page opens '
      'then the store shows it', () async {
    when(
      () => repository.findById('workspace-id', 'sale-id'),
    ).thenAnswer((_) async => Result.success(sale));

    await controllerFor('sale-id').init();

    final state =
        store.state as WorkspaceFinancialRecordDetailsStoreSuccessState;
    expect(state.record, same(sale));
  });

  test('given the record does not exist '
      'when the page opens '
      'then the store fails as not found without reporting an error', () async {
    when(
      () => repository.findById('workspace-id', 'sale-id'),
    ).thenAnswer(
      (_) async => const Result.failure(FinancialRecordNotFoundFailure()),
    );

    await controllerFor('sale-id').init();

    final state =
        store.state as WorkspaceFinancialRecordDetailsStoreFailureState;
    expect(state.failure, isA<FinancialRecordNotFoundFailure>());
  });
}
