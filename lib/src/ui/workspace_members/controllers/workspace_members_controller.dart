import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/member_entity.dart';
import '../../../domain/dto/entities/member_role_enum.dart';
import '../../../domain/failures/owner_member_is_protected_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/member_repository.dart';
import 'workspace_members_store.dart';

class WorkspaceMembersController {
  const WorkspaceMembersController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final MemberRepository repository;

  final WorkspaceMembersStore store;

  final String workspaceId;

  Future<void> init() => loadMembers();

  /// A worker opening the admin module is expected, so being denied isn't
  /// reported as an error. The store is kept between visits: members already
  /// shown stay on screen while they are loaded again, for one added meanwhile.
  Future<void> loadMembers() async {
    final isNothingShown = store.state is! WorkspaceMembersStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceMembersStoreState.loading();
    }

    final result = await repository.findByWorkspace(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceMembersStoreState.failure(result.failure);

      final isAccessDenied = result.failure is WorkspaceAccessDeniedFailure;

      if (isAccessDenied) {
        return;
      }

      result.failure.throwError();
    }

    store.state = WorkspaceMembersStoreState.success(result.success);
  }

  Future<void> changeRole(MemberEntity member, MemberRoleEnum role) async {
    final isAnotherChangeRunning = store.changingMemberUserId != null;

    if (isAnotherChangeRunning) {
      return;
    }

    store.memberChangeFailure = null;
    store.changingMemberUserId = member.userId;

    final result = await repository.changeRole(
      workspaceId,
      memberUserId: member.userId,
      role: role,
    );

    store.changingMemberUserId = null;

    if (result.isFailure) {
      showMemberChangeFailure(result.failure);
      return;
    }

    showMembers([
      for (final shownMember in shownMembers())
        shownMember.userId == member.userId ? result.success : shownMember,
    ]);
  }

  Future<void> remove(MemberEntity member) async {
    final isAnotherChangeRunning = store.changingMemberUserId != null;

    if (isAnotherChangeRunning) {
      return;
    }

    store.memberChangeFailure = null;
    store.changingMemberUserId = member.userId;

    final result = await repository.remove(
      workspaceId,
      memberUserId: member.userId,
    );

    store.changingMemberUserId = null;

    if (result.isFailure) {
      showMemberChangeFailure(result.failure);
      return;
    }

    final remainingMembers = shownMembers().where(
      (shownMember) => shownMember.userId != member.userId,
    );

    showMembers([...remainingMembers]);
  }

  /// The owner being protected and being denied are answers the list shows,
  /// so only other failures are reported.
  void showMemberChangeFailure(Failure failure) {
    final isExpectedAnswer =
        failure is OwnerMemberIsProtectedFailure ||
        failure is WorkspaceAccessDeniedFailure;

    store.memberChangeFailure = failure;

    if (isExpectedAnswer) {
      return;
    }

    failure.throwError();
  }

  List<MemberEntity> shownMembers() {
    return switch (store.state) {
      WorkspaceMembersStoreSuccessState(:final members) => members,
      _ => const [],
    };
  }

  void showMembers(List<MemberEntity> members) {
    store.state = WorkspaceMembersStoreState.success(members);
  }
}
