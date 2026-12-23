import '../dto/entities/catalog_item_entity.dart';
import '../dto/entities/client_entity.dart';
import '../dto/entities/legal_entity_entity.dart';

/// The copy of an invoice's data that each of its events keeps, so changing
/// a client, a price or the legal entity never changes a past invoice.
/// Version 1:
///
/// ```json
/// {
///   "schemaVersion": 1,
///   "series": "1", "number": 1,
///   "issuer": { "legalEntityId", "cnpj", "legalName", "tradeName",
///     "municipalRegistration", "municipalityCode", "taxRegime", "address" },
///   "taker": { "clientId", "name", "cpf", "email" },
///   "items": [{ "catalogItemId", "kind", "name", "description",
///     "unitPriceCents", "quantity", "totalCents" }],
///   "nationalTaxCode": "060101",
///   "totalCents": 8000
/// }
/// ```
///
/// Later events add what they learnt: `nfse` when issued, `errors` when
/// rejected, `failure` when there was no answer.
class InvoiceDataFormat {
  const InvoiceDataFormat({this.schemaVersion = 1});

  final int schemaVersion;

  Map<String, dynamic> fromRecords({
    required String series,
    required int number,
    required String nationalTaxCode,
    required LegalEntityEntity legalEntity,
    required ClientEntity client,
    required CatalogItemEntity catalogItem,
  }) {
    const quantity = 1;
    final totalCents = catalogItem.priceCents * quantity;
    final address = legalEntity.address;

    return {
      'schemaVersion': schemaVersion,
      'series': series,
      'number': number,
      'issuer': {
        'legalEntityId': legalEntity.id,
        'cnpj': legalEntity.cnpj,
        'legalName': legalEntity.legalName,
        'tradeName': legalEntity.tradeName,
        'municipalRegistration': legalEntity.municipalRegistration,
        'municipalityCode': legalEntity.municipalityCode,
        'taxRegime': legalEntity.taxRegime.name,
        'address': {
          'postalCode': address.postalCode,
          'street': address.street,
          'number': address.number,
          'complement': address.complement,
          'district': address.district,
          'city': address.city,
          'state': address.state,
        },
      },
      'taker': {
        'clientId': client.id,
        'name': client.name,
        'cpf': client.cpf,
        'email': client.email,
      },
      'items': [
        {
          'catalogItemId': catalogItem.id,
          'kind': catalogItem.kind.name,
          'name': catalogItem.name,
          'description': catalogItem.description,
          'unitPriceCents': catalogItem.priceCents,
          'quantity': quantity,
          'totalCents': totalCents,
        },
      ],
      'nationalTaxCode': nationalTaxCode,
      'totalCents': totalCents,
    };
  }

  int totalCentsOf(Map<String, dynamic> invoiceData) {
    return invoiceData['totalCents'] as int;
  }

  /// What the financial record says the money was for: the items' names.
  String itemNamesOf(Map<String, dynamic> invoiceData) {
    final items = invoiceData['items'] as List<dynamic>;

    return items
        .map((item) => (item as Map<String, dynamic>)['name'] as String)
        .join(', ');
  }
}
