import '../../domain/dto/entities/address_entity.dart';
import '../../domain/dto/entities/legal_entity_entity.dart';

class LegalEntityJsonFormat {
  const LegalEntityJsonFormat();

  Map<String, dynamic> toJson(LegalEntityEntity legalEntity) {
    return {
      'id': legalEntity.id,
      'cnpj': legalEntity.cnpj,
      'legalName': legalEntity.legalName,
      'tradeName': legalEntity.tradeName,
      'municipalRegistration': legalEntity.municipalRegistration,
      'municipalityCode': legalEntity.municipalityCode,
      'taxRegime': legalEntity.taxRegime.name,
      'address': addressToJson(legalEntity.address),
    };
  }

  Map<String, dynamic> addressToJson(AddressEntity address) {
    return {
      'postalCode': address.postalCode,
      'street': address.street,
      'number': address.number,
      'complement': address.complement,
      'district': address.district,
      'city': address.city,
      'state': address.state,
    };
  }
}
