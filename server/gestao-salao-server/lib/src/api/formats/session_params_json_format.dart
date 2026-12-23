import '../../domain/dto/entities/session_state_enum.dart';
import '../../domain/dto/params/session_item_params.dart';
import '../../domain/dto/params/session_params.dart';

class SessionParamsJsonFormat {
  const SessionParamsJsonFormat();

  /// `{"state": "ongoing", "observations": "…"}`.
  SessionParams fromJson(Map<String, dynamic> json) {
    return SessionParams(
      state: SessionStateEnum.values.asNameMap()[json['state']],
      observations: json['observations'] is String
          ? json['observations'] as String
          : '',
    );
  }

  /// `{"catalogItemId", "name", "quantityUsed", "isTakenFromStock",
  /// "observations"}`; each may be left out.
  SessionItemParams itemFromJson(Map<String, dynamic> json) {
    final quantityUsed = json['quantityUsed'];

    return SessionItemParams(
      catalogItemId: json['catalogItemId'] is String
          ? json['catalogItemId'] as String
          : '',
      name: json['name'] is String ? json['name'] as String : '',
      quantityUsed: quantityUsed is int ? quantityUsed : null,
      isTakenFromStock: json['isTakenFromStock'] == true,
      observations: json['observations'] is String
          ? json['observations'] as String
          : '',
    );
  }
}
