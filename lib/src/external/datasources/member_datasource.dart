import 'package:dio/dio.dart';

import '../../domain/dto/entities/member_addition_entity.dart';
import '../../domain/dto/entities/member_entity.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../../domain/dto/params/add_member_params.dart';
import '../../domain/failures/member_already_exists_failure.dart';
import '../../domain/failures/owner_member_is_protected_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/add_member_params_model.dart';
import '../dto/models/member_addition_model.dart';
import '../dto/models/member_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `MemberAlreadyExistsFailure` and
/// `OwnerMemberIsProtectedFailure` as the server answers them.
class MemberDatasource {
  const MemberDatasource(this.dio);

  final Dio dio;

  Future<List<MemberEntity>> findByWorkspace(String workspaceId) async {
    try {
      final response = await dio.get<List<dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/members',
      );
      final items = response.data ?? [];

      return items
          .cast<Map<String, dynamic>>()
          .map(MemberModel.fromJson)
          .toList();
    } on DioException catch (error) {
      final isForbidden = error.response?.statusCode == 403;

      if (isForbidden) {
        throw WorkspaceAccessDeniedFailure(error.stackTrace);
      }

      rethrow;
    }
  }

  Future<MemberAdditionEntity> add(
    String workspaceId,
    AddMemberParams params,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/members',
        data: AddMemberParamsModel.fromParams(params).toJson(),
      );

      return MemberAdditionModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;

      if (statusCode == 403) {
        throw WorkspaceAccessDeniedFailure(error.stackTrace);
      }

      if (statusCode == 409) {
        throw MemberAlreadyExistsFailure(error.stackTrace);
      }

      rethrow;
    }
  }

  Future<MemberEntity> changeRole(
    String workspaceId, {
    required String memberUserId,
    required MemberRoleEnum role,
  }) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/members/${Uri.encodeComponent(memberUserId)}',
        data: {'role': role.name},
      );

      return MemberModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromMemberChange(error);
    }
  }

  Future<void> remove(
    String workspaceId, {
    required String memberUserId,
  }) async {
    try {
      await dio.delete<void>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/members/${Uri.encodeComponent(memberUserId)}',
      );
    } on DioException catch (error) {
      throw failureFromMemberChange(error);
    }
  }

  /// The server's expected answers to changing or removing a member, or the
  /// error itself.
  Exception failureFromMemberChange(DioException error) {
    return switch (error.response?.statusCode) {
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      409 => OwnerMemberIsProtectedFailure(error.stackTrace),
      _ => error,
    };
  }
}
