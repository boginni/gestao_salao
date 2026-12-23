import '../../../domain/dto/entities/measure_type_enum.dart';
import '../../../domain/dto/entities/session_entity.dart';
import '../../../domain/dto/entities/session_item_entity.dart';
import '../../../domain/dto/entities/session_state_enum.dart';

/// An unknown state reads as `ongoing`: this app is older than the server.
class SessionModel extends SessionEntity {
  const SessionModel({
    required super.id,
    required super.clientId,
    required super.clientName,
    required super.state,
    required super.observations,
    required super.startedAt,
    required super.finishedAt,
    required super.createdAt,
    required super.createdByEmail,
    required super.items,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];

    return SessionModel(
      id: json['id'] as String? ?? '',
      clientId: json['clientId'] as String? ?? '',
      clientName: json['clientName'] as String? ?? '',
      state:
          SessionStateEnum.values.asNameMap()[json['state']] ??
          SessionStateEnum.ongoing,
      observations: json['observations'] as String? ?? '',
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? ''),
      finishedAt: DateTime.tryParse(json['finishedAt'] as String? ?? ''),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      createdByEmail: json['createdByEmail'] as String? ?? '',
      items: itemsJson.cast<Map<String, dynamic>>().map(itemFromJson).toList(),
    );
  }

  static SessionItemEntity itemFromJson(Map<String, dynamic> json) {
    return SessionItemEntity(
      id: json['id'] as String? ?? '',
      catalogItemId: json['catalogItemId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      quantityUsed: json['quantityUsed'] as int?,
      measure: MeasureTypeEnum.values.asNameMap()[json['measure']],
      isTakenFromStock: json['isTakenFromStock'] as bool? ?? false,
      observations: json['observations'] as String? ?? '',
    );
  }
}
