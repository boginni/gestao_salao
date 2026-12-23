import '../../../domain/dto/entities/price_table_entity.dart';

class PriceTableModel extends PriceTableEntity {
  const PriceTableModel({
    required super.id,
    required super.name,
    required super.isDefault,
  });

  factory PriceTableModel.fromJson(Map<String, dynamic> json) {
    return PriceTableModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
