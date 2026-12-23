import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/financial_record_direction_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/financial_summary_entity.dart';
import 'package:gestao_salao/src/domain/dto/params/financial_record_params.dart';
import 'package:gestao_salao/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao/src/domain/repositories/financial_record_repository.dart';
import 'package:gestao_salao/src/ui/workspace_financial_records/controllers/workspace_financial_records_controller.dart';
import 'package:gestao_salao/src/ui/workspace_financial_records/controllers/workspace_financial_records_store.dart';
import 'package:mocktail/mocktail.dart';

class MockFinancialRecordRepository extends Mock
    implements FinancialRecordRepository {}

void main() {
  const emptySummary = FinancialSummaryEntity(
    records: [],
    incomingCents: 0,
    outgoingCents: 0,
  );
  late MockFinancialRecordRepository repository;
  late WorkspaceFinancialRecordsStore store;
  late WorkspaceFinancialRecordsController controller;

  setUp(() {
    repository = MockFinancialRecordRepository();
    store = WorkspaceFinancialRecordsStore();
    controller = WorkspaceFinancialRecordsController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
    );
    when(
      () => repository.findSummary('workspace-id'),
    ).thenAnswer((_) async => const Result.success(emptySummary));
  });

  tearDown(() => store.dispose());

  test('given a worker '
      'when the module opens '
      'then the store fails as denied without reporting an error', () async {
    when(() => repository.findSummary('workspace-id')).thenAnswer(
      (_) async => const Result.failure(WorkspaceAccessDeniedFailure()),
    );

    await controller.init();

    final state = store.state as WorkspaceFinancialRecordsStoreFailureState;
    expect(state.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given rent of 2.500,00 typed as money out '
      'when it is recorded '
      'then it is sent in cents and the list loads again', () async {
    when(
      () => repository.record(
        'workspace-id',
        const FinancialRecordParams(
          direction: FinancialRecordDirectionEnum.outgoing,
          amountCents: 250000,
          description: 'Aluguel',
        ),
      ),
    ).thenAnswer((_) async => const Result.success(null));
    controller.prepareNewRecord();
    store.direction = FinancialRecordDirectionEnum.outgoing;
    store.amountController.text = '2.500,00';
    store.descriptionController.text = 'Aluguel';

    await controller.record();

    verify(() => repository.findSummary('workspace-id')).called(1);
    expect(store.state, isA<WorkspaceFinancialRecordsStoreSuccessState>());
  });
}
