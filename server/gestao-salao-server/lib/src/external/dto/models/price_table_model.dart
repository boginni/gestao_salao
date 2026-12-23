import '../../../domain/dto/entities/price_table_entity.dart';

class PriceTableModel extends PriceTableEntity {
  const PriceTableModel({
    required super.id,
    required super.name,
    required super.isDefault,
  });

  factory PriceTableModel.fromColumns(Map<String, dynamic> columns) {
    return PriceTableModel(
      id: columns['id'].toString(),
      name: columns['name'] as String,
      isDefault: columns['is_default'] as bool,
    );
  }
}
