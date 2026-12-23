import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:invoice_gateway_fake/invoice_gateway_fake.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockDanfseFactory extends Mock implements DanfseFactory {}

void main() {
  DpsEntity dpsNumbered(int number, {String cnpj = '11222333000181'}) {
    return DpsEntity(
      series: '1',
      number: number,
      issuedAt: DateTime.utc(2026, 12, 21, 14),
      competenceDate: DateTime.utc(2026, 12, 21),
      issuingMunicipalityCode: '3550308',
      provider: DpsProviderEntity(
        cnpj: cnpj,
        municipalRegistration: '',
        simplesNacionalStatus: SimplesNacionalStatusEnum.microOrSmallBusiness,
      ),
      taker: const DpsTakerEntity(
        cpf: '12345678909',
        name: 'Maria & Filhos',
        email: '',
      ),
      service: const DpsServiceEntity(
        municipalityCode: '3550308',
        nationalTaxCode: '060101',
        description: 'Corte de cabelo',
      ),
      serviceAmountCents: 5000,
    );
  }

  late MockDanfseFactory danfseFactory;
  late FakeNfseRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      DanfseContentEntity(
        dps: dpsNumbered(1),
        accessKey: '',
        nfseNumber: 0,
        processedAt: DateTime.utc(2026),
        isTestOnly: true,
      ),
    );
  });

  setUp(() {
    danfseFactory = MockDanfseFactory();
    repository = FakeNfseRepositoryImpl(
      FakeNfseAuthorityDatasource(FakeNfseAuthorityStore()),
      danfseFactory,
    );

    when(() => danfseFactory.createPdf(any())).thenAnswer((_) async => [37]);
  });

  test(
    'given a valid DPS when issuing then an NFS-e comes back with its XML, a test-only DANFSe and the exchange',
    () async {
      final result = await repository.issue(dpsNumbered(1));

      final response = result.success as NfseIssuedResponseEntity;
      final content =
          verify(() => danfseFactory.createPdf(captureAny())).captured.single
              as DanfseContentEntity;

      expect(response.dpsId, 'DPS355030821122233300018100001000000000000001');
      expect(response.nfse.number, 1);
      expect(response.nfse.accessKey.length, 50);
      expect(response.nfse.xml, contains('NOT VALID, TEST ONLY'));
      expect(response.nfse.xml, contains('<xNome>Maria &amp; Filhos</xNome>'));
      expect(response.nfse.danfsePdf, [37]);
      expect(content.isTestOnly, isTrue);
      expect(response.exchange.request, contains('"cTribNac":"060101"'));
      expect(response.exchange.response, contains('nfseXmlGZipB64'));
    },
  );

  test(
    'given a DPS already issued when issuing it again then it is rejected',
    () async {
      await repository.issue(dpsNumbered(1));

      final result = await repository.issue(dpsNumbered(1));

      final response = result.success as DpsRejectedResponseEntity;

      expect(response.errors.single.code, 'FAKE-100');
    },
  );

  test(
    'given an invalid DPS when issuing then it is rejected with every error',
    () async {
      final result = await repository.issue(dpsNumbered(0, cnpj: 'not a cnpj'));

      final response = result.success as DpsRejectedResponseEntity;

      expect(response.errors.map((error) => error.code), [
        'FAKE-001',
        'FAKE-004',
      ]);
      expect(response.exchange.response, contains('erros'));
    },
  );

  test(
    'given two providers when issuing then each CNPJ numbers its own NFS-e',
    () async {
      await repository.issue(dpsNumbered(1));

      final secondResult = await repository.issue(dpsNumbered(2));
      final otherProviderResult = await repository.issue(
        dpsNumbered(1, cnpj: '11444777000161'),
      );

      expect((secondResult.success as NfseIssuedResponseEntity).nfse.number, 2);
      expect(
        (otherProviderResult.success as NfseIssuedResponseEntity).nfse.number,
        1,
      );
    },
  );
}
