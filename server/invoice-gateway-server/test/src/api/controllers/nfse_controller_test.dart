import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:invoice_gateway_server/invoice_gateway_server.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

class MockNfseRepository extends Mock implements NfseRepository {}

void main() {
  final dpsBody = {
    'series': '1',
    'number': 1,
    'issuedAt': '2026-12-21T14:00:00Z',
    'competenceDate': '2026-12-21',
    'issuingMunicipalityCode': '3550308',
    'provider': {
      'cnpj': '11222333000181',
      'municipalRegistration': '',
      'simplesNacionalStatus': 'microOrSmallBusiness',
    },
    'taker': {'cpf': '12345678909', 'name': 'Maria', 'email': ''},
    'service': {
      'municipalityCode': '3550308',
      'nationalTaxCode': '060101',
      'description': 'Corte de cabelo',
    },
    'serviceAmountCents': 5000,
  };

  const exchange = AuthorityExchangeEntity(request: '{}', response: '{}');

  late MockNfseRepository repository;

  setUpAll(() {
    registerFallbackValue(
      DpsEntity(
        series: '',
        number: 0,
        issuedAt: DateTime.utc(2026),
        competenceDate: DateTime.utc(2026),
        issuingMunicipalityCode: '',
        provider: const DpsProviderEntity(
          cnpj: '',
          municipalRegistration: '',
          simplesNacionalStatus: SimplesNacionalStatusEnum.notOptedIn,
        ),
        taker: null,
        service: const DpsServiceEntity(
          municipalityCode: '',
          nationalTaxCode: '',
          description: '',
        ),
        serviceAmountCents: 0,
      ),
    );
  });

  setUp(() {
    repository = MockNfseRepository();
  });

  Request postWith(String body) {
    return Request('POST', Uri.parse('http://localhost/nfse'), body: body);
  }

  test(
    'given an issued NFS-e when posting a DPS then it answers 201 with the NFS-e and the exchange',
    () async {
      when(() => repository.issue(any())).thenAnswer(
        (_) async => Result.success(
          NfseIssueResponseEntity.issued(
            dpsId: 'dps-id',
            exchange: exchange,
            nfse: NfseEntity(
              accessKey: 'access-key',
              number: 1,
              processedAt: DateTime.utc(2026, 12, 21, 14, 5),
              xml: '<NFSe/>',
              danfsePdf: const [37, 80],
            ),
          ),
        ),
      );

      final response = await NfseController(
        repository,
      ).issue(postWith(jsonEncode(dpsBody)));
      final body = jsonDecode(await response.readAsString());
      final dps =
          verify(() => repository.issue(captureAny())).captured.single
              as DpsEntity;

      expect(response.statusCode, 201);
      expect(body['status'], 'issued');
      expect(body['nfse']['xml'], '<NFSe/>');
      expect(body['nfse']['danfsePdfBase64'], base64Encode([37, 80]));
      expect(body['exchange'], {'request': '{}', 'response': '{}'});
      expect(dps.serviceAmountCents, 5000);
      expect(dps.taker?.cpf, '12345678909');
    },
  );

  test(
    'given a rejected DPS when posting it then it answers 422 with the errors',
    () async {
      when(() => repository.issue(any())).thenAnswer(
        (_) async => const Result.success(
          NfseIssueResponseEntity.rejected(
            dpsId: 'dps-id',
            exchange: exchange,
            errors: [
              AuthorityMessageEntity(
                code: 'FAKE-100',
                description: 'DPS já recebida.',
                complement: '',
              ),
            ],
          ),
        ),
      );

      final response = await NfseController(
        repository,
      ).issue(postWith(jsonEncode(dpsBody)));
      final body = jsonDecode(await response.readAsString());

      expect(response.statusCode, 422);
      expect(body['status'], 'rejected');
      expect(body['errors'][0]['code'], 'FAKE-100');
    },
  );

  test(
    'given an unknown Simples Nacional status when posting then it answers 400',
    () async {
      final response = await NfseController(repository).issue(
        postWith(
          jsonEncode({
            ...dpsBody,
            'provider': {'cnpj': '11222333000181'},
          }),
        ),
      );

      expect(response.statusCode, 400);
      verifyNever(() => repository.issue(any()));
    },
  );

  test(
    'given a body that is not JSON when posting then it answers 400',
    () async {
      final response = await NfseController(repository).issue(postWith('{'));

      expect(response.statusCode, 400);
    },
  );
}
