import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/member_addition_entity.dart';
import '../dto/entities/member_entity.dart';
import '../dto/entities/member_role_enum.dart';
import '../dto/params/add_member_params.dart';

/// Fails with `WorkspaceAccessDeniedFailure` for anyone but the workspace's
/// owners and admins.
abstract interface class MemberRepository {
  Future<Result<List<MemberEntity>>> findByWorkspace(String workspaceId);

  /// Fails with `MemberAlreadyExistsFailure` when the email is already a
  /// member.
  Future<Result<MemberAdditionEntity>> add(
    String workspaceId,
    AddMemberParams params,
  );

  /// Fails with `OwnerMemberIsProtectedFailure` for the owner.
  Future<Result<MemberEntity>> changeRole(
    String workspaceId, {
    required String memberUserId,
    required MemberRoleEnum role,
  });

  /// Fails with `OwnerMemberIsProtectedFailure` for the owner.
  Future<Result<void>> remove(
    String workspaceId, {
    required String memberUserId,
  });
}
