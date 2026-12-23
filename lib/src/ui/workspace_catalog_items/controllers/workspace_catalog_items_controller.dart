import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/repositories/catalog_item_repository.dart';
import 'workspace_catalog_items_store.dart';

/// The services or the products module, as [kind] says.
class WorkspaceCatalogItemsController {
  const WorkspaceCatalogItemsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    required this.kind,
  });

  final CatalogItemRepository repository;

  final WorkspaceCatalogItemsStore store;

  final String workspaceId;

  final CatalogItemKindEnum kind;

  Future<void> init() => loadCatalogItems();

  /// What is already shown stays on screen while it loads again, for one
  /// registered, edited or deleted meanwhile.
  Future<void> loadCatalogItems() async {
    final isNothingShown =
        store.state is! WorkspaceCatalogItemsStoreSuccessState &&
        store.state is! WorkspaceCatalogItemsStoreEmptyState;

    if (isNothingShown) {
      store.state = WorkspaceCatalogItemsStoreState.loading();
    }

    final result = await repository.findByWorkspace(workspaceId, kind: kind);

    if (result.isFailure) {
      store.state = WorkspaceCatalogItemsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final catalogItems = result.success;

    if (catalogItems.isEmpty) {
      store.state = WorkspaceCatalogItemsStoreState.empty();
      return;
    }

    store.state = WorkspaceCatalogItemsStoreState.success(catalogItems);
  }
}
