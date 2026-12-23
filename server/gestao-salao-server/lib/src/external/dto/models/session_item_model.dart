import '../../../domain/dto/entities/session_item_entity.dart';

class SessionItemModel extends SessionItemEntity {
  const SessionItemModel({
    required super.id,
    required super.catalogItemId,
    required super.name,
    required super.quantityUsed,
    required super.measure,
    required super.isTakenFromStock,
    required super.observations,
  });

  factory SessionItemModel.fromColumns(Map<String, dynamic> columns) {
    return SessionItemModel(
      id: columns['id'].toString(),
      catalogItemId: columns['item_id']?.toString() ?? '',
      name: columns['name'] as String,
      quantityUsed: columns['quantity_used'] as int?,
      measure: columns['measure'] as String? ?? '',
      isTakenFromStock: columns['stock_movement_id'] != null,
      observations: columns['observations'] as String,
    );
  }

  Map<String, dynamic> toChangeData() {
    return {
      'id': id,
      'catalogItemId': catalogItemId,
      'name': name,
      'quantityUsed': quantityUsed,
      'measure': measure,
      'isTakenFromStock': isTakenFromStock,
      'observations': observations,
    };
  }
}
