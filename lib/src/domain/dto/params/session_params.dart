import '../entities/session_state_enum.dart';

class SessionParams {
  const SessionParams({required this.state, required this.observations});

  final SessionStateEnum state;

  final String observations;
}
