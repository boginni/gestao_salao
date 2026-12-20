import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/location_entity.dart';
import '../dto/params/location_params.dart';

abstract interface class LocationRepository {
  /// Every member sees them; anyone else gets a `WorkspaceAccessDeniedFailure`.
  Future<Result<List<LocationEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Owners and admins only. Fails with `InvalidLocationParamsFailure` for a
  /// missing name, an invalid address or a default PJ of another workspace.
  Future<Result<LocationEntity>> create(
    String workspaceId,
    LocationParams params, {
    required String requestedByUserId,
  });

  /// Like [create], and fails with `LocationNotFoundFailure`.
  Future<Result<LocationEntity>> update(
    String workspaceId,
    String locationId,
    LocationParams params, {
    required String requestedByUserId,
  });
}
