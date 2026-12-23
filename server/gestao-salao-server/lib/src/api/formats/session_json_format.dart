import '../../domain/dto/entities/session_entity.dart';
import '../../domain/dto/entities/session_item_entity.dart';

class SessionJsonFormat {
  const SessionJsonFormat();

  Map<String, Object?> toJson(SessionEntity session) {
    return {
      'id': session.id,
      'clientId': session.clientId,
      'clientName': session.clientName,
      'state': session.state.name,
      'observations': session.observations,
      'startedAt': session.startedAt?.toIso8601String(),
      'finishedAt': session.finishedAt?.toIso8601String(),
      'createdAt': session.createdAt.toIso8601String(),
      'createdByEmail': session.createdByEmail,
      'items': session.items.map(itemToJson).toList(),
    };
  }

  Map<String, Object?> itemToJson(SessionItemEntity sessionItem) {
    return {
      'id': sessionItem.id,
      'catalogItemId': sessionItem.catalogItemId,
      'name': sessionItem.name,
      'quantityUsed': sessionItem.quantityUsed,
      'measure': sessionItem.measure,
      'isTakenFromStock': sessionItem.isTakenFromStock,
      'observations': sessionItem.observations,
    };
  }
}
