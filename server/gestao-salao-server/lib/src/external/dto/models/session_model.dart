import '../../../domain/dto/entities/session_entity.dart';
import '../../../domain/dto/entities/session_state_enum.dart';
import 'session_item_model.dart';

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
    required List<SessionItemModel> super.items,
  });

  factory SessionModel.fromColumns(
    Map<String, dynamic> columns,
    List<SessionItemModel> items,
  ) {
    return SessionModel(
      id: columns['id'].toString(),
      clientId: columns['client_person_id'].toString(),
      clientName: columns['client_name'] as String? ?? '',
      state: SessionStateEnum.values.byName(columns['state'] as String),
      observations: columns['observations'] as String,
      startedAt: (columns['started_at'] as DateTime?)?.toUtc(),
      finishedAt: (columns['finished_at'] as DateTime?)?.toUtc(),
      createdAt: (columns['created_at'] as DateTime).toUtc(),
      createdByEmail: columns['created_by_email'] as String? ?? '',
      items: items,
    );
  }

  /// The whole session, items included, as `au_changes` keeps it.
  Map<String, dynamic> toChangeData() {
    return {
      'clientId': clientId,
      'clientName': clientName,
      'state': state.name,
      'observations': observations,
      'startedAt': startedAt?.toIso8601String(),
      'finishedAt': finishedAt?.toIso8601String(),
      'items': [
        for (final sessionItem in items.cast<SessionItemModel>())
          sessionItem.toChangeData(),
      ],
    };
  }
}
