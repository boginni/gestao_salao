import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../../attached_files/components/attached_files_section_component.dart';
import '../../attached_files/controllers/attached_files_controller.dart';
import '../../client_sessions/components/client_sessions_section_component.dart';
import '../../client_sessions/controllers/client_sessions_controller.dart';
import '../../workspace_session/workspace_session_route.dart';
import '../components/delete_client_dialog.dart';
import '../components/workspace_client_form_component.dart';
import '../components/workspace_client_form_failure_component.dart';
import '../components/workspace_client_form_random_fill_button.dart';
import '../controllers/workspace_client_form_controller.dart';
import '../controllers/workspace_client_form_store.dart';

class WorkspaceClientFormPage extends StatefulWidget {
  const WorkspaceClientFormPage({
    super.key,
    required this.controller,
    this.filesController,
    this.sessionsController,
  });

  final WorkspaceClientFormController controller;

  /// Null while creating: files need a saved record to attach to.
  final AttachedFilesController? filesController;

  /// Null while creating, like [filesController].
  final ClientSessionsController? sessionsController;

  @override
  State<WorkspaceClientFormPage> createState() =>
      _WorkspaceClientFormPageState();
}

class _WorkspaceClientFormPageState extends State<WorkspaceClientFormPage> {
  WorkspaceClientFormController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
        widget.filesController?.init();
        widget.sessionsController?.init();
      },
    );
  }

  void openClients() {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: WorkspaceModuleEnum.clients,
      ),
    );
  }

  void openSession(String sessionId) {
    context.goToRoute(
      WorkspaceSessionRoute(
        workspaceId: controller.workspaceId,
        sessionId: sessionId,
      ),
    );
  }

  Future<void> confirmDeletion() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return const DeleteClientDialog();
      },
    );

    if (isConfirmed != true) {
      return;
    }

    await controller.delete(onDeleted: openClients);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filesController = widget.filesController;
    final sessionsController = widget.sessionsController;

    return Scaffold(
      appBar: AppBar(
        actions: [
          WorkspaceClientFormRandomFillButton(store: controller.store),
          if (controller.isEditing)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: confirmDeletion,
            ),
        ],
        leading: IconButton(
          tooltip: l10n.back_to_clients,
          icon: const Icon(Icons.close),
          onPressed: openClients,
        ),
        title: Text(
          controller.isEditing ? l10n.edit_client : l10n.register_client,
        ),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceClientFormStoreInitialState() => const SizedBox.shrink(),
            WorkspaceClientFormStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceClientFormStoreSuccessState() =>
              WorkspaceClientFormComponent(
                store: controller.store,
                onSave: () => controller.save(onSaved: openClients),
                sections: [
                  if (sessionsController != null)
                    ClientSessionsSectionComponent(
                      store: sessionsController.store,
                      onCreate: () => sessionsController.createSession(
                        onCreated: openSession,
                      ),
                      onOpen: openSession,
                      onTryAgain: sessionsController.init,
                    ),
                  if (filesController != null)
                    AttachedFilesSectionComponent(
                      store: filesController.store,
                      onAdd: filesController.addFile,
                      onDelete: filesController.delete,
                      onTryAgain: filesController.init,
                    ),
                ],
              ),
            WorkspaceClientFormStoreFailureState(:final failure) =>
              WorkspaceClientFormFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
