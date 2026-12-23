import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/client_entity.dart';
import 'package:gestao_salao/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao/src/domain/failures/client_not_found_failure.dart';
import 'package:gestao_salao/src/domain/repositories/client_repository.dart';
import 'package:gestao_salao/src/ui/workspace_client_form/controllers/workspace_client_form_controller.dart';
import 'package:gestao_salao/src/ui/workspace_client_form/controllers/workspace_client_form_store.dart';
import 'package:gestao_salao/src/ui/workspace_client_form/entities/client_form_mode_enum.dart';
import 'package:mocktail/mocktail.dart';

class MockClientRepository extends Mock implements ClientRepository {}

void main() {
  late MockClientRepository repository;
  late WorkspaceClientFormStore store;

  const client = ClientEntity(
    id: 'client-id',
    name: 'Ana Souza',
    cpf: '12345678909',
    email: 'ana@example.com',
    phone: '(11) 98765-4321',
  );

  setUpAll(() {
    registerFallbackValue(
      const ClientParams(name: '', cpf: '', email: '', phone: ''),
    );
  });

  setUp(() {
    repository = MockClientRepository();
    store = WorkspaceClientFormStore();
  });

  tearDown(() => store.dispose());

  WorkspaceClientFormController controllerFor(ClientFormModeEnum mode) {
    return WorkspaceClientFormController(
      repository,
      store: store,
      mode: mode,
      workspaceId: 'workspace-id',
      clientId: mode == ClientFormModeEnum.edition ? 'client-id' : null,
    );
  }

  Future<void> showForm(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Form(key: store.formKey, child: const SizedBox()),
        ),
      ),
    );
  }

  test('given an edition of an existing client '
      'when init runs '
      'then the form is filled with its data', () async {
    when(
      () => repository.findById('workspace-id', 'client-id'),
    ).thenAnswer((_) async => const Result.success(client));

    await controllerFor(ClientFormModeEnum.edition).init();

    expect(store.state, isA<WorkspaceClientFormStoreSuccessState>());
    expect(store.nameController.text, 'Ana Souza');
    expect(store.cpfController.text, '12345678909');
  });

  testWidgets('given a typed client '
      'when it is saved '
      'then it is sent, the form empties and onSaved runs', (tester) async {
    var wasSaved = false;
    when(
      () => repository.create('workspace-id', any()),
    ).thenAnswer((_) async => const Result.success(client));
    store.nameController.text = 'Ana Souza';
    await showForm(tester);

    await controllerFor(
      ClientFormModeEnum.creation,
    ).save(onSaved: () => wasSaved = true);

    expect(wasSaved, isTrue);
    expect(store.nameController.text, isEmpty);
    expect(store.state, isA<WorkspaceClientFormStoreInitialState>());
  });

  test('given a client deleted meanwhile '
      'when it is deleted '
      'then the form shows why and stays open', () async {
    var wasDeleted = false;
    when(
      () => repository.delete('workspace-id', 'client-id'),
    ).thenAnswer((_) async => const Result.failure(ClientNotFoundFailure()));

    await controllerFor(
      ClientFormModeEnum.edition,
    ).delete(onDeleted: () => wasDeleted = true);

    expect(store.savingFailure, isA<ClientNotFoundFailure>());
    expect(wasDeleted, isFalse);
  });

  test('given an existing client '
      'when it is deleted '
      'then onDeleted runs', () async {
    var wasDeleted = false;
    when(
      () => repository.delete('workspace-id', 'client-id'),
    ).thenAnswer((_) async => const Result.success(null));

    await controllerFor(
      ClientFormModeEnum.edition,
    ).delete(onDeleted: () => wasDeleted = true);

    expect(wasDeleted, isTrue);
  });
}
