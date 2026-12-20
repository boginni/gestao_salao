import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_edition_random_fill_button.dart';
import '../components/workspace_edition_failure_component.dart';
import '../components/workspace_edition_form_component.dart';
import '../controllers/workspace_edition_controller.dart';
import '../controllers/workspace_edition_store.dart';

class WorkspaceEditionPage extends StatefulWidget {
  const WorkspaceEditionPage({
    super.key,
    required this.controller,
  });

  final WorkspaceEditionController controller;

  @override
  State<WorkspaceEditionPage> createState() => _WorkspaceEditionPageState();
}

class _WorkspaceEditionPageState extends State<WorkspaceEditionPage> {
  WorkspaceEditionController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openAdmin() {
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
        actions: [WorkspaceEditionRandomFillButton(store: controller.store)],
        leading: IconButton(
          tooltip: l10n.back_to_admin,
          icon: const Icon(Icons.close),
          onPressed: openAdmin,
        ),
        title: Text(l10n.edit_workspace),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceEditionStoreInitialState() => const SizedBox.shrink(),
            WorkspaceEditionStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceEditionStoreSuccessState() =>
              WorkspaceEditionFormComponent(
                store: controller.store,
                onSave: () => controller.save(onSaved: openAdmin),
              ),
            WorkspaceEditionStoreFailureState(:final failure) =>
              WorkspaceEditionFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
