import 'session_item_entity.dart';
import 'session_state_enum.dart';

/// The work done on a client: what was used, notes and files. A client's
/// sessions are their history.
class SessionEntity {
  const SessionEntity({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.state,
    required this.observations,
    required this.startedAt,
    required this.finishedAt,
    required this.createdAt,
    required this.createdByEmail,
    required this.items,
  });

  final String id;

  final String clientId;

  final String clientName;

  final SessionStateEnum state;

  final String observations;

  final DateTime? startedAt;

  final DateTime? finishedAt;

  final DateTime createdAt;

  final String createdByEmail;

  final List<SessionItemEntity> items;
}
