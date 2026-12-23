import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:test/test.dart';

void main() {
  final dps = DpsEntity(
    series: '1',
    number: 42,
    issuedAt: DateTime.utc(2026, 12, 21, 14),
    competenceDate: DateTime.utc(2026, 12, 21),
    issuingMunicipalityCode: '3550308',
    provider: const DpsProviderEntity(
      cnpj: '11222333000181',
      municipalRegistration: '',
      simplesNacionalStatus: SimplesNacionalStatusEnum.microOrSmallBusiness,
    ),
    taker: null,
    service: const DpsServiceEntity(
      municipalityCode: '3550308',
      nationalTaxCode: '060101',
      description: 'Corte de cabelo',
    ),
    serviceAmountCents: 5000,
  );

  test(
    'given a DPS when formatting its id then it follows the official 45 characters',
    () {
      final dpsId = const DpsIdFormat().format(dps);

      expect(dpsId, 'DPS355030821122233300018100001000000000000042');
      expect(dpsId.length, 45);
    },
  );
}
