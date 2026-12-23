import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/entities/measure_type_enum.dart';

class CatalogItemModel extends CatalogItemEntity {
  const CatalogItemModel({
    required super.id,
    required super.kind,
    required super.name,
    required super.description,
    required super.priceCents,
    super.measure,
    super.contentAmount,
  });

  /// The server only saves known kinds, so an unknown one means this app is
  /// older than the server: it reads as `service`.
  factory CatalogItemModel.fromJson(Map<String, dynamic> json) {
    return CatalogItemModel(
      id: json['id'] as String? ?? '',
      kind:
          CatalogItemKindEnum.values.asNameMap()[json['kind']] ??
          CatalogItemKindEnum.service,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priceCents: json['priceCents'] as int? ?? 0,
      measure:
          MeasureTypeEnum.values.asNameMap()[json['measure']] ??
          MeasureTypeEnum.unit,
      contentAmount: json['contentAmount'] as int? ?? 1,
    );
  }
}
