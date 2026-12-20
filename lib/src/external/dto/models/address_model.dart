import '../../../domain/dto/entities/address_entity.dart';

class AddressModel extends AddressEntity {
  const AddressModel({
    required super.postalCode,
    required super.street,
    required super.number,
    required super.complement,
    required super.district,
    required super.city,
    required super.state,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      postalCode: json['postalCode'] as String? ?? '',
      street: json['street'] as String? ?? '',
      number: json['number'] as String? ?? '',
      complement: json['complement'] as String? ?? '',
      district: json['district'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
    );
  }

  factory AddressModel.fromEntity(AddressEntity address) {
    return AddressModel(
      postalCode: address.postalCode,
      street: address.street,
      number: address.number,
      complement: address.complement,
      district: address.district,
      city: address.city,
      state: address.state,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'postalCode': postalCode,
      'street': street,
      'number': number,
      'complement': complement,
      'district': district,
      'city': city,
      'state': state,
    };
  }
}
