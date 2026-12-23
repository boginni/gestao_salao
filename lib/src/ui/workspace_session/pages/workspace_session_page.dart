import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../attached_files/components/attached_files_section_component.dart';
import '../../attached_files/controllers/attached_files_controller.dart';
import '../../workspace_client_form/workspace_client_form_route.dart';
import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/add_session_item_dialog.dart';
import '../components/workspace_session_failure_component.dart';
import '../components/workspace_session_success_component.dart';
import '../controllers/workspace_session_controller.dart';
import '../controllers/workspace_session_store.dart';

class WorkspaceSessionPage extends StatefulWidget {
  const WorkspaceSessionPage({
    super.key,
    required this.controller,
    required this.filesController,
  });

  final WorkspaceSessionController controller;

  /// Null when the route has no valid ids.
  final AttachedFilesController? filesController;

  @override
  State<WorkspaceSessionPage> createState() => _WorkspaceSessionPageState();
}

class _WorkspaceSessionPageState extends State<WorkspaceSessionPage> {
  WorkspaceSessionController get controller => widget.controller;

  WorkspaceSessionStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
        widget.filesController?.init();
      },
    );
  }

  /// Back to the client's page, where their history is; to the clients
  /// module when the session never loaded.
  void openClient() {
    final shownState = store.state;

    if (shownState is WorkspaceSessionStoreSuccessState) {
      context.goToRoute(
        WorkspaceClientEditionRoute(
          workspaceId: controller.workspaceId,
          clientId: shownState.session.clientId,
        ),
      );
      return;
    }

    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: WorkspaceModuleEnum.clients,
      ),
    );
  }

  Future<void> addItem(WorkspaceSessionStoreSuccessState shownState) async {
    controller.prepareNewItem();

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AddSessionItemDialog(
          store: store,
          catalogItems: shownState.catalogItems,
        );
      },
    );

    if (isConfirmed ?? false) {
      await controller.addItem();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filesController = widget.filesController;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.back_to_the_client,
          icon: const Icon(Icons.close),
          onPressed: openClient,
        ),
        title: Text(l10n.session),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          final shownState = store.state;

          return switch (shownState) {
            WorkspaceSessionStoreInitialState() => const SizedBox.shrink(),
            WorkspaceSessionStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceSessionStoreSuccessState(:final session) =>
              WorkspaceSessionSuccessComponent(
                session: session,
                store: store,
                onChangeState: controller.changeState,
                onSaveObservations: controller.saveObservations,
                onAddItem: () => addItem(shownState),
                onRemoveItem: controller.removeItem,
                sections: [
                  if (filesController != null)
                    AttachedFilesSectionComponent(
                      store: filesController.store,
                      onAdd: filesController.addFile,
                      onDelete: filesController.delete,
                      onTryAgain: filesController.init,
                    ),
                ],
              ),
            WorkspaceSessionStoreFailureState(:final failure) =>
              WorkspaceSessionFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
