import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/member_addition_entity.dart';
import '../dto/entities/member_entity.dart';
import '../dto/entities/member_role_enum.dart';
import '../dto/params/add_member_params.dart';

/// Only a workspace's owners and admins see or add its members; anyone else
/// gets a `WorkspaceAccessDeniedFailure`, whether the workspace exists or not.
abstract interface class MemberRepository {
  Future<Result<List<MemberEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Adds the person with [params]'s email, creating their account first when
  /// they don't have one.
  Future<Result<MemberAdditionEntity>> add(
    String workspaceId,
    AddMemberParams params, {
    required String requestedByUserId,
  });

  /// To `admin` or `worker`. The owner can't be changed
  /// (`OwnerMemberIsProtectedFailure`).
  Future<Result<MemberEntity>> changeRole(
    String workspaceId, {
    required String memberUserId,
    required MemberRoleEnum? role,
    required String requestedByUserId,
  });

  /// The owner can't be removed (`OwnerMemberIsProtectedFailure`).
  Future<Result<void>> remove(
    String workspaceId, {
    required String memberUserId,
    required String requestedByUserId,
  });
}
