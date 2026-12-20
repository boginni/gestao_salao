import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_edition/workspace_edition_route.dart';
import '../../workspaces/workspaces_route.dart';
import '../controllers/workspace_details_controller.dart';
import '../controllers/workspace_details_store.dart';
import 'delete_workspace_dialog.dart';
import 'workspace_details_success_component.dart';

/// The workspace's name and address in the admin module, to edit or delete.
class WorkspaceDetailsView extends StatefulWidget {
  const WorkspaceDetailsView({
    super.key,
    required this.controller,
  });

  final WorkspaceDetailsController controller;

  @override
  State<WorkspaceDetailsView> createState() => _WorkspaceDetailsViewState();
}

class _WorkspaceDetailsViewState extends State<WorkspaceDetailsView> {
  WorkspaceDetailsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openEdition() {
    context.goToRoute(
      WorkspaceEditionRoute(workspaceId: controller.workspaceId),
    );
  }

  Future<void> confirmDeletion(String workspaceName) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return DeleteWorkspaceDialog(workspaceName: workspaceName);
      },
    );

    if (isConfirmed != true || !mounted) {
      return;
    }

    await controller.delete(
      onDeleted: () => context.goToRoute(WorkspacesRoute()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        final store = controller.store;

        return switch (store.state) {
          WorkspaceDetailsStoreInitialState() => const SizedBox.shrink(),
          WorkspaceDetailsStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceDetailsStoreSuccessState(:final workspace) =>
            WorkspaceDetailsSuccessComponent(
              workspace: workspace,
              isDeleting: store.isDeleting,
              deletionFailure: store.deletionFailure,
              onEdit: openEdition,
              onDelete: () => confirmDeletion(workspace.name),
            ),
          WorkspaceDetailsStoreFailureState() => Text(
            context.l10n.could_not_load_this_workspace,
          ),
        };
      },
    );
  }
}
