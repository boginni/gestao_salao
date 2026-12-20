import '../../domain/dto/entities/location_entity.dart';

class LocationJsonFormat {
  const LocationJsonFormat();

  Map<String, dynamic> toJson(LocationEntity location) {
    final address = location.address;

    return {
      'id': location.id,
      'name': location.name,
      'address': {
        'postalCode': address.postalCode,
        'street': address.street,
        'number': address.number,
        'complement': address.complement,
        'district': address.district,
        'city': address.city,
        'state': address.state,
      },
      'defaultLegalEntityId': location.defaultLegalEntityId,
    };
  }
}
