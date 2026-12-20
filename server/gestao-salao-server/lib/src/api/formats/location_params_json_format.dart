import '../../domain/dto/entities/address_entity.dart';
import '../../domain/dto/params/location_params.dart';

/// Missing or mistyped fields become empty, for the repository to refuse.
class LocationParamsJsonFormat {
  const LocationParamsJsonFormat();

  LocationParams fromJson(Map<String, dynamic> json) {
    final addressJson = json['address'];
    final address = addressJson is Map<String, dynamic>
        ? addressJson
        : const <String, dynamic>{};
    final defaultLegalEntityId = json['defaultLegalEntityId'];

    return LocationParams(
      name: textOf(json['name']),
      address: AddressEntity(
        postalCode: textOf(address['postalCode']),
        street: textOf(address['street']),
        number: textOf(address['number']),
        complement: textOf(address['complement']),
        district: textOf(address['district']),
        city: textOf(address['city']),
        state: textOf(address['state']),
      ),
      defaultLegalEntityId: defaultLegalEntityId is String
          ? defaultLegalEntityId
          : null,
    );
  }

  String textOf(Object? jsonValue) => jsonValue is String ? jsonValue : '';
}
