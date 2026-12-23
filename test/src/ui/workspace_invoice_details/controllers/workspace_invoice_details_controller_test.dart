import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/repositories/invoice_repository.dart';
import 'package:gestao_salao/src/ui/workspace_invoice_details/controllers/workspace_invoice_details_controller.dart';
import 'package:gestao_salao/src/ui/workspace_invoice_details/controllers/workspace_invoice_details_store.dart';
import 'package:mocktail/mocktail.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}

void main() {
  late WorkspaceInvoiceDetailsStore store;

  setUp(() => store = WorkspaceInvoiceDetailsStore());

  tearDown(() => store.dispose());

  WorkspaceInvoiceDetailsController controllerFor({String? invoiceId}) {
    return WorkspaceInvoiceDetailsController(
      MockInvoiceRepository(),
      store: store,
      workspaceId: 'workspace-id',
      invoiceId: invoiceId,
    );
  }

  test('given a page address without an invoice id '
      'when init runs '
      'then the store fails with invalid route params', () async {
    await controllerFor().init();

    final state = store.state as WorkspaceInvoiceDetailsStoreFailureState;
    expect(state.failure, isA<InvalidRouteParamsFailure>());
  });

  test('given a closed event '
      'when it is toggled twice '
      'then it opens and closes again', () {
    final controller = controllerFor(invoiceId: 'invoice-id');

    controller.toggleEvent('event-id');
    expect(store.expandedEventIds, {'event-id'});

    controller.toggleEvent('event-id');
    expect(store.expandedEventIds, isEmpty);
  });
}
