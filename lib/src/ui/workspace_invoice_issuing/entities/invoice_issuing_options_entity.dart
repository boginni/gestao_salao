import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/client_entity.dart';
import '../../../domain/dto/entities/legal_entity_entity.dart';

/// What can be chosen when issuing: any list may be empty, and the form then
/// says what to register first.
class InvoiceIssuingOptionsEntity {
  const InvoiceIssuingOptionsEntity({
    required this.legalEntities,
    required this.clients,
    required this.services,
  });

  final List<LegalEntityEntity> legalEntities;

  final List<ClientEntity> clients;

  final List<CatalogItemEntity> services;
}
