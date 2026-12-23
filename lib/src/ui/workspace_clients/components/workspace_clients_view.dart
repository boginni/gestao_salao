import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/client_entity.dart';
import '../../workspace_client_form/workspace_client_form_route.dart';
import '../controllers/workspace_clients_controller.dart';
import '../controllers/workspace_clients_store.dart';
import 'workspace_clients_empty_component.dart';
import 'workspace_clients_failure_component.dart';
import 'workspace_clients_success_component.dart';

/// The clients module.
class WorkspaceClientsView extends StatefulWidget {
  const WorkspaceClientsView({
    super.key,
    required this.controller,
  });

  final WorkspaceClientsController controller;

  @override
  State<WorkspaceClientsView> createState() => _WorkspaceClientsViewState();
}

class _WorkspaceClientsViewState extends State<WorkspaceClientsView> {
  WorkspaceClientsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openRegistration() {
    context.goToRoute(
      WorkspaceClientCreationRoute(workspaceId: controller.workspaceId),
    );
  }

  void openEdition(ClientEntity client) {
    context.goToRoute(
      WorkspaceClientEditionRoute(
        workspaceId: controller.workspaceId,
        clientId: client.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        return switch (controller.store.state) {
          WorkspaceClientsStoreInitialState() => const SizedBox.shrink(),
          WorkspaceClientsStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceClientsStoreEmptyState() => WorkspaceClientsEmptyComponent(
            onRegister: openRegistration,
          ),
          WorkspaceClientsStoreSuccessState(:final clients) =>
            WorkspaceClientsSuccessComponent(
              clients: clients,
              onAdd: openRegistration,
              onEdit: openEdition,
            ),
          WorkspaceClientsStoreFailureState() =>
            WorkspaceClientsFailureComponent(
              onTryAgain: controller.loadClients,
            ),
        };
      },
    );
  }
}
