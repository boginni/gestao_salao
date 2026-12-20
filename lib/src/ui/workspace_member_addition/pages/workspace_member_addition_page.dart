import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_member_addition_random_fill_button.dart';
import '../components/workspace_member_addition_failure_component.dart';
import '../components/workspace_member_addition_form_component.dart';
import '../components/workspace_member_addition_success_component.dart';
import '../controllers/workspace_member_addition_controller.dart';
import '../controllers/workspace_member_addition_store.dart';

class WorkspaceMemberAdditionPage extends StatefulWidget {
  const WorkspaceMemberAdditionPage({
    super.key,
    required this.controller,
  });

  final WorkspaceMemberAdditionController controller;

  @override
  State<WorkspaceMemberAdditionPage> createState() =>
      _WorkspaceMemberAdditionPageState();
}

class _WorkspaceMemberAdditionPageState
    extends State<WorkspaceMemberAdditionPage> {
  WorkspaceMemberAdditionController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openMembers() {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: WorkspaceModuleEnum.admin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        actions: [
          WorkspaceMemberAdditionRandomFillButton(store: controller.store),
        ],
        leading: IconButton(
          tooltip: l10n.back_to_members,
          icon: const Icon(Icons.close),
          onPressed: openMembers,
        ),
        title: Text(l10n.add_member),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceMemberAdditionStoreInitialState() =>
              WorkspaceMemberAdditionFormComponent(
                store: controller.store,
                onAdd: controller.add,
              ),
            WorkspaceMemberAdditionStoreSuccessState(:final addition) =>
              WorkspaceMemberAdditionSuccessComponent(
                addition: addition,
                onBackToMembers: openMembers,
              ),
            WorkspaceMemberAdditionStoreFailureState() =>
              const WorkspaceMemberAdditionFailureComponent(),
          };
        },
      ),
    );
  }
}
