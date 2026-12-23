import '../../../domain/dto/entities/address_entity.dart';
import '../../../domain/dto/entities/location_entity.dart';

class LocationModel extends LocationEntity {
  const LocationModel({
    required super.id,
    required super.name,
    required super.address,
    required super.defaultLegalEntityId,
  });

  factory LocationModel.fromColumns(Map<String, dynamic> columns) {
    return LocationModel(
      id: columns['id'].toString(),
      name: columns['name'] as String,
      address: AddressEntity(
        postalCode: columns['postal_code'] as String,
        street: columns['street'] as String,
        number: columns['street_number'] as String,
        complement: columns['complement'] as String,
        district: columns['district'] as String,
        city: columns['city'] as String,
        state: columns['state'] as String,
      ),
      defaultLegalEntityId: columns['default_legal_entity_id']?.toString(),
    );
  }

  Map<String, dynamic> toChangeData() {
    return {
      'name': name,
      'address': {
        'postalCode': address.postalCode,
        'street': address.street,
        'number': address.number,
        'complement': address.complement,
        'district': address.district,
        'city': address.city,
        'state': address.state,
      },
      'defaultLegalEntityId': defaultLegalEntityId,
    };
  }
}
