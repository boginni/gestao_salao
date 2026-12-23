import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/legal_entity_entity.dart';
import '../../workspace_legal_entity_form/workspace_legal_entity_form_route.dart';
import '../controllers/workspace_legal_entities_controller.dart';
import '../controllers/workspace_legal_entities_store.dart';
import 'workspace_legal_entities_empty_component.dart';
import 'workspace_legal_entities_failure_component.dart';
import 'workspace_legal_entities_success_component.dart';

/// The fiscal data section of the admin module.
class WorkspaceLegalEntitiesView extends StatefulWidget {
  const WorkspaceLegalEntitiesView({
    super.key,
    required this.controller,
  });

  final WorkspaceLegalEntitiesController controller;

  @override
  State<WorkspaceLegalEntitiesView> createState() =>
      _WorkspaceLegalEntitiesViewState();
}

class _WorkspaceLegalEntitiesViewState
    extends State<WorkspaceLegalEntitiesView> {
  WorkspaceLegalEntitiesController get controller => widget.controller;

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
      WorkspaceLegalEntityCreationRoute(workspaceId: controller.workspaceId),
    );
  }

  void openEdition(LegalEntityEntity legalEntity) {
    context.goToRoute(
      WorkspaceLegalEntityEditionRoute(
        workspaceId: controller.workspaceId,
        legalEntityId: legalEntity.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        return switch (controller.store.state) {
          WorkspaceLegalEntitiesStoreInitialState() => const SizedBox.shrink(),
          WorkspaceLegalEntitiesStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceLegalEntitiesStoreEmptyState() =>
            WorkspaceLegalEntitiesEmptyComponent(onRegister: openRegistration),
          WorkspaceLegalEntitiesStoreSuccessState(:final legalEntities) =>
            WorkspaceLegalEntitiesSuccessComponent(
              legalEntities: legalEntities,
              cardsScrollController: controller.store.cardsScrollController,
              onAdd: openRegistration,
              onEdit: openEdition,
            ),
          WorkspaceLegalEntitiesStoreFailureState(:final failure) =>
            WorkspaceLegalEntitiesFailureComponent(
              failure: failure,
              onTryAgain: controller.loadLegalEntities,
            ),
        };
      },
    );
  }
}
