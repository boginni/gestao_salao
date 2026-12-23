import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/logic/invoice_data_format.dart';

void main() {
  const invoiceDataFormat = InvoiceDataFormat();

  test('given a rejected invoice copy '
      'when it is read '
      'then its taker, issuer, total and reasons come out', () {
    final invoiceData = {
      'issuer': {'legalName': 'Salão Bela Ltda', 'tradeName': ''},
      'taker': {'name': 'Ana Souza', 'cpf': '12345678909'},
      'items': [
        {'name': 'Corte feminino'},
      ],
      'totalCents': 8000,
      'errors': [
        {'code': 'FAKE-002', 'description': 'Município emissor inválido.'},
      ],
    };

    expect(invoiceDataFormat.takerName(invoiceData), 'Ana Souza');
    expect(invoiceDataFormat.issuerName(invoiceData), 'Salão Bela Ltda');
    expect(invoiceDataFormat.itemNames(invoiceData), ['Corte feminino']);
    expect(invoiceDataFormat.totalCents(invoiceData), 8000);
    expect(invoiceDataFormat.rejectionReasons(invoiceData), [
      'FAKE-002: Município emissor inválido.',
    ]);
    expect(invoiceDataFormat.nfseAccessKey(invoiceData), isEmpty);
  });

  test('given a copy with missing or mistyped fields '
      'when it is read '
      'then it reads as empty instead of failing', () {
    final invoiceData = {'taker': 'not an object', 'totalCents': '80'};

    expect(invoiceDataFormat.takerName(invoiceData), isEmpty);
    expect(invoiceDataFormat.totalCents(invoiceData), 0);
    expect(invoiceDataFormat.itemNames(invoiceData), isEmpty);
  });

  test('given an issued copy with its DANFSe '
      'when the PDF is read '
      'then its bytes come out', () {
    final invoiceData = {
      'nfse': {'danfsePdfBase64': 'JVBERg=='},
    };

    expect(invoiceDataFormat.danfsePdf(invoiceData), [37, 80, 68, 70]);
  });

  test('given a copy without a DANFSe or with broken base64 '
      'when the PDF is read '
      'then there is none', () {
    expect(invoiceDataFormat.danfsePdf(const {}), isNull);
    expect(
      invoiceDataFormat.danfsePdf({
        'nfse': {'danfsePdfBase64': 'not base64!'},
      }),
      isNull,
    );
  });
}
