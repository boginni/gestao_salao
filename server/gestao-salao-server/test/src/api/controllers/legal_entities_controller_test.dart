import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:gestao_salao_server/src/api/controllers/legal_entities_controller.dart';
import 'package:gestao_salao_server/src/api/extensions/request_extensions.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/legal_entity_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/user_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_legal_entity_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/legal_entity_already_exists_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/legal_entity_not_found_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/domain/repositories/legal_entity_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

class MockLegalEntityRepository extends Mock implements LegalEntityRepository {}

void main() {
  const address = AddressEntity(
    postalCode: '01310100',
    street: 'Avenida Paulista',
    number: '1000',
    complement: '',
    district: 'Bela Vista',
    city: 'São Paulo',
    state: 'SP',
  );

  const legalEntity = LegalEntityEntity(
    id: 'legal-entity-id',
    cnpj: '11222333000181',
    legalName: 'Salão Exemplo Ltda',
    tradeName: 'Salão Exemplo',
    municipalRegistration: '',
    municipalityCode: '3550308',
    taxRegime: TaxRegimeEnum.simplesNacional,
    address: address,
  );

  final legalEntityBody = jsonEncode({
    'cnpj': '11.222.333/0001-81',
    'legalName': 'Salão Exemplo Ltda',
    'tradeName': 'Salão Exemplo',
    'municipalRegistration': '',
    'taxRegime': 'simplesNacional',
    'address': {
      'postalCode': '01310-100',
      'street': 'Avenida Paulista',
      'number': '1000',
      'complement': '',
      'district': 'Bela Vista',
      'city': 'São Paulo',
      'state': 'SP',
    },
  });

  late MockLegalEntityRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const LegalEntityParams(
        cnpj: '',
        legalName: '',
        tradeName: '',
        municipalRegistration: '',
        municipalityCode: '3550308',
        taxRegime: null,
        address: address,
      ),
    );
  });

  setUp(() {
    repository = MockLegalEntityRepository();
  });

  Handler routed(LegalEntitiesController controller) {
    Handler signedIn(Handler handler) {
      return (request) => handler(
        request.change(
          context: {
            signedInUserContextKey: const UserEntity(
              id: 'user-id',
              firebaseUid: 'firebase-uid',
              email: 'owner@example.com',
            ),
          },
        ),
      );
    }

    return (Router()
          ..get(
            '/workspaces/<workspaceId>/legal-entities',
            signedIn(controller.findByWorkspace),
          )
          ..post(
            '/workspaces/<workspaceId>/legal-entities',
            signedIn(controller.create),
          )
          ..patch(
            '/workspaces/<workspaceId>/legal-entities/<legalEntityId>',
            signedIn(controller.update),
          ))
        .call;
  }

  Future<Response> send(
    String method, {
    String path = '/workspaces/workspace-id/legal-entities',
    String body = '',
  }) async {
    return routed(LegalEntitiesController(repository))(
      Request(method, Uri.parse('http://localhost$path'), body: body),
    );
  }

  void answerCreateWith(Result<LegalEntityEntity> result) {
    when(
      () => repository.create(
        'workspace-id',
        any(),
        requestedByUserId: 'user-id',
      ),
    ).thenAnswer((_) async => result);
  }

  test('given the user manages the workspace '
      'when GET legal entities is answered '
      'then the body lists them with their address', () async {
    when(
      () => repository.findByWorkspace(
        'workspace-id',
        requestedByUserId: 'user-id',
      ),
    ).thenAnswer((_) async => const Result.success([legalEntity]));

    final response = await send('GET');

    expect(response.statusCode, 200);
    expect(jsonDecode(await response.readAsString()), [
      {
        'id': 'legal-entity-id',
        'cnpj': '11222333000181',
        'legalName': 'Salão Exemplo Ltda',
        'tradeName': 'Salão Exemplo',
        'municipalRegistration': '',
        'municipalityCode': '3550308',
        'taxRegime': 'simplesNacional',
        'address': {
          'postalCode': '01310100',
          'street': 'Avenida Paulista',
          'number': '1000',
          'complement': '',
          'district': 'Bela Vista',
          'city': 'São Paulo',
          'state': 'SP',
        },
      },
    ]);
  });

  test('given the user may not manage the workspace '
      'when GET legal entities is answered '
      'then it answers 403', () async {
    when(
      () => repository.findByWorkspace(
        'workspace-id',
        requestedByUserId: 'user-id',
      ),
    ).thenAnswer(
      (_) async => const Result.failure(WorkspaceAccessDeniedFailure()),
    );

    final response = await send('GET');

    expect(response.statusCode, 403);
  });

  test('given a valid body '
      'when POST legal entities is answered '
      'then it answers 201 and passes the parsed params on', () async {
    answerCreateWith(const Result.success(legalEntity));

    final response = await send('POST', body: legalEntityBody);

    expect(response.statusCode, 201);
    final params =
        verify(
              () => repository.create(
                'workspace-id',
                captureAny(),
                requestedByUserId: 'user-id',
              ),
            ).captured.single
            as LegalEntityParams;
    expect(params.cnpj, '11.222.333/0001-81');
    expect(params.taxRegime, TaxRegimeEnum.simplesNacional);
    expect(params.address.city, 'São Paulo');
  });

  test('given the body is not JSON '
      'when POST legal entities is answered '
      'then it answers 400 without calling the repository', () async {
    final response = await send('POST', body: 'not json');

    expect(response.statusCode, 400);
    verifyZeroInteractions(repository);
  });

  test('given the repository rejects the params '
      'when POST legal entities is answered '
      'then it answers 400', () async {
    answerCreateWith(
      const Result.failure(InvalidLegalEntityParamsFailure()),
    );

    final response = await send('POST', body: legalEntityBody);

    expect(response.statusCode, 400);
  });

  test('given the CNPJ is already in the workspace '
      'when POST legal entities is answered '
      'then it answers 409', () async {
    answerCreateWith(
      const Result.failure(LegalEntityAlreadyExistsFailure()),
    );

    final response = await send('POST', body: legalEntityBody);

    expect(response.statusCode, 409);
  });

  test('given the legal entity is not in the workspace '
      'when PATCH legal entity is answered '
      'then it answers 404', () async {
    when(
      () => repository.update(
        'workspace-id',
        'missing-id',
        any(),
        requestedByUserId: 'user-id',
      ),
    ).thenAnswer(
      (_) async => const Result.failure(LegalEntityNotFoundFailure()),
    );

    final response = await send(
      'PATCH',
      path: '/workspaces/workspace-id/legal-entities/missing-id',
      body: legalEntityBody,
    );

    expect(response.statusCode, 404);
  });
}
