import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_entity.dart';
import '../../workspace_member_addition/workspace_member_addition_route.dart';
import '../controllers/workspace_members_controller.dart';
import '../controllers/workspace_members_store.dart';
import 'remove_member_dialog.dart';
import 'workspace_members_failure_component.dart';
import 'workspace_members_success_component.dart';

/// The members section of the admin module.
class WorkspaceMembersView extends StatefulWidget {
  const WorkspaceMembersView({
    super.key,
    required this.controller,
  });

  final WorkspaceMembersController controller;

  @override
  State<WorkspaceMembersView> createState() => _WorkspaceMembersViewState();
}

class _WorkspaceMembersViewState extends State<WorkspaceMembersView> {
  WorkspaceMembersController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openMemberAddition() {
    context.goToRoute(
      WorkspaceMemberAdditionRoute(workspaceId: controller.workspaceId),
    );
  }

  Future<void> confirmRemoval(MemberEntity member) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return RemoveMemberDialog(memberEmail: member.email);
      },
    );

    if (isConfirmed != true) {
      return;
    }

    await controller.remove(member);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        final store = controller.store;

        return switch (store.state) {
          WorkspaceMembersStoreInitialState() => const SizedBox.shrink(),
          WorkspaceMembersStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceMembersStoreSuccessState(:final members) =>
            WorkspaceMembersSuccessComponent(
              members: members,
              changingMemberUserId: store.changingMemberUserId,
              memberChangeFailure: store.memberChangeFailure,
              onAddMember: openMemberAddition,
              onChangeRole: controller.changeRole,
              onRemove: confirmRemoval,
            ),
          WorkspaceMembersStoreFailureState(:final failure) =>
            WorkspaceMembersFailureComponent(
              failure: failure,
              onTryAgain: controller.loadMembers,
            ),
        };
      },
    );
  }
}
