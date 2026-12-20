import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_legal_entity_form_random_fill_button.dart';
import '../components/workspace_legal_entity_form_component.dart';
import '../components/workspace_legal_entity_form_failure_component.dart';
import '../controllers/workspace_legal_entity_form_controller.dart';
import '../controllers/workspace_legal_entity_form_store.dart';
import '../entities/legal_entity_form_mode_enum.dart';

class WorkspaceLegalEntityFormPage extends StatefulWidget {
  const WorkspaceLegalEntityFormPage({
    super.key,
    required this.controller,
  });

  final WorkspaceLegalEntityFormController controller;

  @override
  State<WorkspaceLegalEntityFormPage> createState() =>
      _WorkspaceLegalEntityFormPageState();
}

class _WorkspaceLegalEntityFormPageState
    extends State<WorkspaceLegalEntityFormPage> {
  WorkspaceLegalEntityFormController get controller => widget.controller;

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
    final isEditing = controller.mode == LegalEntityFormModeEnum.edition;

    return Scaffold(
      appBar: AppBar(
        actions: [
          WorkspaceLegalEntityFormRandomFillButton(store: controller.store),
        ],
        leading: IconButton(
          tooltip: l10n.back_to_admin,
          icon: const Icon(Icons.close),
          onPressed: openAdmin,
        ),
        title: Text(
          isEditing ? l10n.edit_legal_entity : l10n.register_legal_entity,
        ),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceLegalEntityFormStoreInitialState() =>
              const SizedBox.shrink(),
            WorkspaceLegalEntityFormStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceLegalEntityFormStoreSuccessState() =>
              WorkspaceLegalEntityFormComponent(
                store: controller.store,
                onSave: () => controller.save(onSaved: openAdmin),
              ),
            WorkspaceLegalEntityFormStoreFailureState(:final failure) =>
              WorkspaceLegalEntityFormFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
