import 'dart:convert';

import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:invoice_gateway_danfse/invoice_gateway_danfse.dart';
import 'package:test/test.dart';

void main() {
  final content = DanfseContentEntity(
    dps: DpsEntity(
      series: '1',
      number: 1,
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
    ),
    accessKey: '35503082211222333000181000000000000126120000000010',
    nfseNumber: 1,
    processedAt: DateTime.utc(2026, 12, 21, 14, 5),
    isTestOnly: true,
  );

  test('given an NFS-e when creating its DANFSe then it is a PDF', () async {
    final pdf = await const DanfsePdfFactoryImpl().createPdf(content);

    expect(ascii.decode(pdf.take(5).toList()), '%PDF-');
  });
}
