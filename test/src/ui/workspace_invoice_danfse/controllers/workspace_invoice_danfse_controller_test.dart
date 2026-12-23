import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/invoice_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/invoice_event_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/invoice_event_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/invoice_status_enum.dart';
import 'package:gestao_salao/src/domain/failures/invoice_has_no_danfse_failure.dart';
import 'package:gestao_salao/src/domain/repositories/invoice_repository.dart';
import 'package:gestao_salao/src/ui/workspace_invoice_danfse/controllers/workspace_invoice_danfse_controller.dart';
import 'package:gestao_salao/src/ui/workspace_invoice_danfse/controllers/workspace_invoice_danfse_store.dart';
import 'package:mocktail/mocktail.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}

void main() {
  late MockInvoiceRepository repository;
  late WorkspaceInvoiceDanfseStore store;
  late WorkspaceInvoiceDanfseController controller;

  InvoiceEntity invoiceWithLastData(Map<String, dynamic> invoiceData) {
    return InvoiceEntity(
      id: 'invoice-id',
      series: '1',
      number: 4,
      status: InvoiceStatusEnum.issued,
      createdAt: DateTime.utc(2026, 12, 21),
      events: [
        InvoiceEventEntity(
          id: 'event-id',
          sequence: 2,
          kind: InvoiceEventKindEnum.issued,
          createdAt: DateTime.utc(2026, 12, 21),
          createdByEmail: 'owner@example.com',
          data: invoiceData,
          requestBody: null,
          responseBody: null,
        ),
      ],
    );
  }

  setUp(() {
    repository = MockInvoiceRepository();
    store = WorkspaceInvoiceDanfseStore();
    controller = WorkspaceInvoiceDanfseController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
      invoiceId: 'invoice-id',
    );
  });

  tearDown(() => store.dispose());

  test('given an issued invoice '
      'when init runs '
      'then its DANFSe is shown', () async {
    when(() => repository.findById('workspace-id', 'invoice-id')).thenAnswer(
      (_) async => Result.success(
        invoiceWithLastData({
          'nfse': {'danfsePdfBase64': 'JVBERg=='},
        }),
      ),
    );

    await controller.init();

    final state = store.state as WorkspaceInvoiceDanfseStoreSuccessState;
    expect(state.pdfBytes, [37, 80, 68, 70]);
    expect(state.invoiceNumber, 4);
  });

  test('given a rejected invoice '
      'when init runs '
      'then the page says only issued ones have a DANFSe', () async {
    when(
      () => repository.findById('workspace-id', 'invoice-id'),
    ).thenAnswer((_) async => Result.success(invoiceWithLastData(const {})));

    await controller.init();

    final state = store.state as WorkspaceInvoiceDanfseStoreFailureState;
    expect(state.failure, isA<InvoiceHasNoDanfseFailure>());
  });
}
