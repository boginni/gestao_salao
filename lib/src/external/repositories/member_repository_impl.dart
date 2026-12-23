import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/member_addition_entity.dart';
import '../../domain/dto/entities/member_entity.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../../domain/dto/params/add_member_params.dart';
import '../../domain/repositories/member_repository.dart';
import '../datasources/member_datasource.dart';

class MemberRepositoryImpl implements MemberRepository {
  const MemberRepositoryImpl(this.datasource);

  final MemberDatasource datasource;

  @override
  Future<Result<List<MemberEntity>>> findByWorkspace(String workspaceId) async {
    try {
      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<MemberAdditionEntity>> add(
    String workspaceId,
    AddMemberParams params,
  ) async {
    final normalizedParams = AddMemberParams(
      email: params.email.trim().toLowerCase(),
      name: params.name.trim(),
      role: params.role,
    );

    try {
      return Result.success(
        await datasource.add(workspaceId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<MemberEntity>> changeRole(
    String workspaceId, {
    required String memberUserId,
    required MemberRoleEnum role,
  }) async {
    try {
      return Result.success(
        await datasource.changeRole(
          workspaceId,
          memberUserId: memberUserId,
          role: role,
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
  }) async {
    try {
      await datasource.remove(workspaceId, memberUserId: memberUserId);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
