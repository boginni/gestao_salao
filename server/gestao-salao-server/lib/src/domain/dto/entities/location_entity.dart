import 'address_entity.dart';

/// One address of a workspace, where its schedule, services and products
/// live.
class LocationEntity {
  const LocationEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.defaultLegalEntityId,
  });

  final String id;

  final String name;

  final AddressEntity address;

  /// The PJ that issues this location's invoices unless another is chosen;
  /// null until one is picked.
  final String? defaultLegalEntityId;

  @override
  bool operator ==(Object other) =>
      other is LocationEntity &&
      other.id == id &&
      other.name == name &&
      other.address == address &&
      other.defaultLegalEntityId == defaultLegalEntityId;

  @override
  int get hashCode => Object.hash(id, name, address, defaultLegalEntityId);
}
