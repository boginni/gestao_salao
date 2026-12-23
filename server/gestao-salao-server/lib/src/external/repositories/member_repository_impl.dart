import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/member_addition_entity.dart';
import '../../domain/dto/entities/member_entity.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../../domain/dto/params/add_member_params.dart';
import '../../domain/failures/invalid_member_params_failure.dart';
import '../../domain/failures/member_already_exists_failure.dart';
import '../../domain/failures/member_not_found_failure.dart';
import '../../domain/failures/owner_member_is_protected_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/member_repository.dart';
import '../datasources/firebase_account_datasource.dart';
import '../datasources/postgres_member_datasource.dart';

class MemberRepositoryImpl implements MemberRepository {
  const MemberRepositoryImpl(this.memberDatasource, this.accountDatasource);

  final PostgresMemberDatasource memberDatasource;

  final FirebaseAccountDatasource accountDatasource;

  @override
  Future<Result<List<MemberEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  }) async {
    try {
      final canManageMembers = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageMembers == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(
        await memberDatasource.findByWorkspace(workspaceId),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<MemberAdditionEntity>> add(
    String workspaceId,
    AddMemberParams params, {
    required String requestedByUserId,
  }) async {
    final email = params.email.trim().toLowerCase();
    final typedName = params.name.trim();
    final personName = typedName.isEmpty ? email : typedName;
    final role = params.role;
    final isEmailValid = email.contains('@') && !email.contains(' ');
    final isRoleAllowed = role != null && role.canBeGivenToNewMembers;
    final hasInvalidParams = !isEmailValid || !isRoleAllowed;

    if (hasInvalidParams) {
      return Result.failure(InvalidMemberParamsFailure(StackTrace.current));
    }

    try {
      final canManageMembers = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageMembers == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final knownUserId = await memberDatasource.findUserIdByEmail(email);
      var hasCreatedAccount = false;
      String userId;

      if (knownUserId != null) {
        userId = knownUserId;
      } else {
        final existingAccount = await accountDatasource.findByEmail(email);
        final account =
            existingAccount ?? await accountDatasource.create(email);

        hasCreatedAccount = existingAccount == null;

        if (hasCreatedAccount) {
          await accountDatasource.sendPasswordSetupEmail(email);
        }

        userId = await memberDatasource.saveKnownUser(account);
      }

      final member = await memberDatasource.insertMember(
        workspaceId,
        userId: userId,
        role: role,
        personName: personName,
        changedByUserId: requestedByUserId,
      );

      if (member == null) {
        return Result.failure(MemberAlreadyExistsFailure(StackTrace.current));
      }

      return Result.success(
        MemberAdditionEntity(
          member: member,
          hasCreatedAccount: hasCreatedAccount,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<MemberEntity>> changeRole(
    String workspaceId, {
    required String memberUserId,
    required MemberRoleEnum? role,
    required String requestedByUserId,
  }) async {
    final isRoleRefused = role == null || !role.canBeGivenToNewMembers;

    if (isRoleRefused) {
      return Result.failure(InvalidMemberParamsFailure(StackTrace.current));
    }

    try {
      final canManageMembers = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageMembers == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final currentRole = await memberDatasource.findRole(
        workspaceId,
        memberUserId,
      );

      if (currentRole == null) {
        return Result.failure(MemberNotFoundFailure(StackTrace.current));
      }

      if (currentRole == MemberRoleEnum.owner) {
        return Result.failure(
          OwnerMemberIsProtectedFailure(StackTrace.current),
        );
      }

      return Result.success(
        await memberDatasource.updateRole(
          workspaceId,
          userId: memberUserId,
          role: role,
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> remove(
    String workspaceId, {
    required String memberUserId,
    required String requestedByUserId,
  }) async {
    try {
      final canManageMembers = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageMembers == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final currentRole = await memberDatasource.findRole(
        workspaceId,
        memberUserId,
      );

      if (currentRole == null) {
        return Result.failure(MemberNotFoundFailure(StackTrace.current));
      }

      if (currentRole == MemberRoleEnum.owner) {
        return Result.failure(
          OwnerMemberIsProtectedFailure(StackTrace.current),
        );
      }

      await memberDatasource.deleteMember(
        workspaceId,
        userId: memberUserId,
        changedByUserId: requestedByUserId,
      );

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
