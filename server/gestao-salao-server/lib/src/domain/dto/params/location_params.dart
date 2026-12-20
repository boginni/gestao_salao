import '../entities/address_entity.dart';

/// What creating or editing a location sends.
class LocationParams {
  const LocationParams({
    required this.name,
    required this.address,
    required this.defaultLegalEntityId,
  });

  final String name;

  final AddressEntity address;

  /// Null leaves the location without a default PJ.
  final String? defaultLegalEntityId;

  @override
  bool operator ==(Object other) =>
      other is LocationParams &&
      other.name == name &&
      other.address == address &&
      other.defaultLegalEntityId == defaultLegalEntityId;

  @override
  int get hashCode => Object.hash(name, address, defaultLegalEntityId);
}
