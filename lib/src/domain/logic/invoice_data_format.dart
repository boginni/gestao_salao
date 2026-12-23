import 'dart:convert';
import 'dart:typed_data';

/// Reads an invoice event's data copy (schema in the server's
/// `InvoiceDataFormat`). A field missing or of another type reads as empty
/// or zero, so an older or newer copy still shows.
class InvoiceDataFormat {
  const InvoiceDataFormat();

  static final _base64Shape = RegExp(r'^[A-Za-z0-9+/]+={0,2}$');

  Map<String, dynamic> objectAt(Map<String, dynamic> parent, String fieldName) {
    final child = parent[fieldName];

    return child is Map<String, dynamic> ? child : const {};
  }

  String textAt(Map<String, dynamic> parent, String fieldName) {
    final child = parent[fieldName];

    return child is String ? child : '';
  }

  String takerName(Map<String, dynamic> invoiceData) {
    return textAt(objectAt(invoiceData, 'taker'), 'name');
  }

  String takerCpf(Map<String, dynamic> invoiceData) {
    return textAt(objectAt(invoiceData, 'taker'), 'cpf');
  }

  /// The trade name, or the legal name when there is none.
  String issuerName(Map<String, dynamic> invoiceData) {
    final issuer = objectAt(invoiceData, 'issuer');
    final tradeName = textAt(issuer, 'tradeName');

    return tradeName.isEmpty ? textAt(issuer, 'legalName') : tradeName;
  }

  String issuerCnpj(Map<String, dynamic> invoiceData) {
    return textAt(objectAt(invoiceData, 'issuer'), 'cnpj');
  }

  List<String> itemNames(Map<String, dynamic> invoiceData) {
    final items = invoiceData['items'];

    if (items is! List<dynamic>) {
      return const [];
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map((invoiceItem) => textAt(invoiceItem, 'name'))
        .toList();
  }

  int totalCents(Map<String, dynamic> invoiceData) {
    final totalCents = invoiceData['totalCents'];

    return totalCents is int ? totalCents : 0;
  }

  /// Empty until the authority issues it.
  String nfseAccessKey(Map<String, dynamic> invoiceData) {
    return textAt(objectAt(invoiceData, 'nfse'), 'accessKey');
  }

  /// The DANFSe, the NFS-e's printable copy, once issued; null before, or
  /// when it can't be read.
  Uint8List? danfsePdf(Map<String, dynamic> invoiceData) {
    final pdfBase64 = textAt(objectAt(invoiceData, 'nfse'), 'danfsePdfBase64');

    final isBase64 =
        pdfBase64.length % 4 == 0 && _base64Shape.hasMatch(pdfBase64);

    if (isBase64 == false) {
      return null;
    }

    return base64Decode(pdfBase64);
  }

  /// `FAKE-002: Município emissor inválido.` for each error of a rejection.
  List<String> rejectionReasons(Map<String, dynamic> invoiceData) {
    final errors = invoiceData['errors'];

    if (errors is! List<dynamic>) {
      return const [];
    }

    return errors
        .whereType<Map<String, dynamic>>()
        .map(
          (error) =>
              '${textAt(error, 'code')}: ${textAt(error, 'description')}',
        )
        .toList();
  }
}
