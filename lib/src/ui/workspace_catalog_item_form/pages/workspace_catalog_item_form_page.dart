import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../workspace_catalog_items/extensions/catalog_item_kind_enum_extensions.dart';
import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../../attached_files/components/attached_files_section_component.dart';
import '../../attached_files/controllers/attached_files_controller.dart';
import '../components/delete_catalog_item_dialog.dart';
import '../components/workspace_catalog_item_form_component.dart';
import '../components/workspace_catalog_item_form_failure_component.dart';
import '../components/workspace_catalog_item_form_random_fill_button.dart';
import '../controllers/workspace_catalog_item_form_controller.dart';
import '../controllers/workspace_catalog_item_form_store.dart';

class WorkspaceCatalogItemFormPage extends StatefulWidget {
  const WorkspaceCatalogItemFormPage({
    super.key,
    required this.controller,
    this.filesController,
  });

  final WorkspaceCatalogItemFormController controller;

  /// Null while creating: files need a saved record to attach to.
  final AttachedFilesController? filesController;

  @override
  State<WorkspaceCatalogItemFormPage> createState() =>
      _WorkspaceCatalogItemFormPageState();
}

class _WorkspaceCatalogItemFormPageState
    extends State<WorkspaceCatalogItemFormPage> {
  WorkspaceCatalogItemFormController get controller => widget.controller;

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

  /// Before an edited item loads, its kind is unknown: services, the most
  /// common, is the way back.
  void openModule() {
    final isProduct = controller.store.kind == CatalogItemKindEnum.product;

    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: isProduct
            ? WorkspaceModuleEnum.products
            : WorkspaceModuleEnum.services,
      ),
    );
  }

  Future<void> confirmDeletion() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return const DeleteCatalogItemDialog();
      },
    );

    if (isConfirmed != true) {
      return;
    }

    await controller.delete(onDeleted: openModule);
  }

  String title(AppLocalizations l10n) {
    final kind = controller.store.kind ?? CatalogItemKindEnum.service;

    return controller.isEditing
        ? kind.editLabel(l10n)
        : kind.registerLabel(l10n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filesController = widget.filesController;

    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            actions: [
              WorkspaceCatalogItemFormRandomFillButton(store: controller.store),
              if (controller.isEditing)
                IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: confirmDeletion,
                ),
            ],
            leading: IconButton(
              tooltip: l10n.go_back,
              icon: const Icon(Icons.close),
              onPressed: openModule,
            ),
            title: Text(title(l10n)),
          ),
          body: switch (controller.store.state) {
            WorkspaceCatalogItemFormStoreInitialState() =>
              const SizedBox.shrink(),
            WorkspaceCatalogItemFormStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceCatalogItemFormStoreSuccessState() =>
              WorkspaceCatalogItemFormComponent(
                store: controller.store,
                onSave: () => controller.save(onSaved: openModule),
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
            WorkspaceCatalogItemFormStoreFailureState(:final failure) =>
              WorkspaceCatalogItemFormFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          },
        );
      },
    );
  }
}
