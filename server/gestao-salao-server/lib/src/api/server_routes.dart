import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'controllers/authentication_controller.dart';
import 'controllers/health_controller.dart';
import 'controllers/legal_entities_controller.dart';
import 'controllers/locations_controller.dart';
import 'controllers/catalog_items_controller.dart';
import 'controllers/price_tables_controller.dart';
import 'controllers/stock_movements_controller.dart';
import 'controllers/clients_controller.dart';
import 'controllers/files_controller.dart';
import 'controllers/sessions_controller.dart';
import 'controllers/financial_records_controller.dart';
import 'controllers/invoices_controller.dart';
import 'controllers/members_controller.dart';
import 'controllers/workspaces_controller.dart';
import 'cors_headers_middleware.dart';

class ServerRoutes {
  const ServerRoutes({
    required this.allowedOrigin,
    required this.authentication,
    required this.workspaces,
    required this.members,
    required this.legalEntities,
    required this.locations,
    required this.catalogItems,
    required this.priceTables,
    required this.stockMovements,
    required this.financialRecords,
    required this.clients,
    required this.files,
    required this.sessions,
    required this.invoices,
    this.health = const HealthController(),
  });

  final String allowedOrigin;

  final AuthenticationController authentication;

  final WorkspacesController workspaces;

  final MembersController members;

  final LegalEntitiesController legalEntities;

  final LocationsController locations;

  final CatalogItemsController catalogItems;

  final PriceTablesController priceTables;

  final StockMovementsController stockMovements;

  final FinancialRecordsController financialRecords;

  final ClientsController clients;

  final FilesController files;

  final SessionsController sessions;

  final InvoicesController invoices;

  final HealthController health;

  Handler get handler {
    final router = Router()
      ..get('/health', health.check)
      ..get(
        '/workspaces',
        authentication.requireSignedInUser(workspaces.findMine),
      )
      ..post(
        '/workspaces',
        authentication.requireSignedInUser(workspaces.create),
      )
      ..patch(
        '/workspaces/<workspaceId>',
        authentication.requireSignedInUser(workspaces.update),
      )
      ..delete(
        '/workspaces/<workspaceId>',
        authentication.requireSignedInUser(workspaces.delete),
      )
      ..get(
        '/workspaces/<workspaceId>/members',
        authentication.requireSignedInUser(members.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/members',
        authentication.requireSignedInUser(members.add),
      )
      ..patch(
        '/workspaces/<workspaceId>/members/<userId>',
        authentication.requireSignedInUser(members.changeRole),
      )
      ..delete(
        '/workspaces/<workspaceId>/members/<userId>',
        authentication.requireSignedInUser(members.remove),
      )
      ..get(
        '/workspaces/<workspaceId>/legal-entities',
        authentication.requireSignedInUser(legalEntities.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/legal-entities',
        authentication.requireSignedInUser(legalEntities.create),
      )
      ..patch(
        '/workspaces/<workspaceId>/legal-entities/<legalEntityId>',
        authentication.requireSignedInUser(legalEntities.update),
      )
      ..get(
        '/workspaces/<workspaceId>/locations',
        authentication.requireSignedInUser(locations.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/locations',
        authentication.requireSignedInUser(locations.create),
      )
      ..patch(
        '/workspaces/<workspaceId>/locations/<locationId>',
        authentication.requireSignedInUser(locations.update),
      )
      ..get(
        '/workspaces/<workspaceId>/clients',
        authentication.requireSignedInUser(clients.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/clients',
        authentication.requireSignedInUser(clients.create),
      )
      ..patch(
        '/workspaces/<workspaceId>/clients/<clientId>',
        authentication.requireSignedInUser(clients.update),
      )
      ..delete(
        '/workspaces/<workspaceId>/clients/<clientId>',
        authentication.requireSignedInUser(clients.delete),
      )
      ..get(
        '/workspaces/<workspaceId>/clients/<clientId>/sessions',
        authentication.requireSignedInUser(sessions.findByClient),
      )
      ..post(
        '/workspaces/<workspaceId>/clients/<clientId>/sessions',
        authentication.requireSignedInUser(sessions.create),
      )
      ..get(
        '/workspaces/<workspaceId>/sessions/<sessionId>',
        authentication.requireSignedInUser(sessions.findById),
      )
      ..patch(
        '/workspaces/<workspaceId>/sessions/<sessionId>',
        authentication.requireSignedInUser(sessions.update),
      )
      ..post(
        '/workspaces/<workspaceId>/sessions/<sessionId>/items',
        authentication.requireSignedInUser(sessions.addItem),
      )
      ..delete(
        '/workspaces/<workspaceId>/sessions/<sessionId>/items/<sessionItemId>',
        authentication.requireSignedInUser(sessions.removeItem),
      )
      ..get(
        '/workspaces/<workspaceId>/sessions/<sessionId>/files',
        authentication.requireSignedInUser(files.findBySession),
      )
      ..post(
        '/workspaces/<workspaceId>/sessions/<sessionId>/files',
        authentication.requireSignedInUser(files.attachToSession),
      )
      ..post(
        '/workspaces/<workspaceId>/file-uploads',
        authentication.requireSignedInUser(files.prepareUpload),
      )
      ..delete(
        '/workspaces/<workspaceId>/files/<fileId>',
        authentication.requireSignedInUser(files.delete),
      )
      ..get(
        '/workspaces/<workspaceId>/clients/<clientId>/files',
        authentication.requireSignedInUser(files.findByClient),
      )
      ..post(
        '/workspaces/<workspaceId>/clients/<clientId>/files',
        authentication.requireSignedInUser(files.attachToClient),
      )
      ..get(
        '/workspaces/<workspaceId>/catalog-items/<catalogItemId>/files',
        authentication.requireSignedInUser(files.findByCatalogItem),
      )
      ..post(
        '/workspaces/<workspaceId>/catalog-items/<catalogItemId>/files',
        authentication.requireSignedInUser(files.attachToCatalogItem),
      )
      ..get(
        '/workspaces/<workspaceId>/catalog-items',
        authentication.requireSignedInUser(catalogItems.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/catalog-items',
        authentication.requireSignedInUser(catalogItems.create),
      )
      ..patch(
        '/workspaces/<workspaceId>/catalog-items/<catalogItemId>',
        authentication.requireSignedInUser(catalogItems.update),
      )
      ..delete(
        '/workspaces/<workspaceId>/catalog-items/<catalogItemId>',
        authentication.requireSignedInUser(catalogItems.delete),
      )
      ..get(
        '/workspaces/<workspaceId>/stock-movements',
        authentication.requireSignedInUser(stockMovements.findByWorkspace),
      )
      ..get(
        '/workspaces/<workspaceId>/catalog-items/<catalogItemId>/stock-movements',
        authentication.requireSignedInUser(stockMovements.findByItem),
      )
      ..post(
        '/workspaces/<workspaceId>/catalog-items/<catalogItemId>/stock-movements',
        authentication.requireSignedInUser(stockMovements.record),
      )
      ..get(
        '/workspaces/<workspaceId>/price-tables',
        authentication.requireSignedInUser(priceTables.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/price-tables',
        authentication.requireSignedInUser(priceTables.create),
      )
      ..patch(
        '/workspaces/<workspaceId>/price-tables/<priceTableId>',
        authentication.requireSignedInUser(priceTables.rename),
      )
      ..get(
        '/workspaces/<workspaceId>/price-tables/<priceTableId>/prices',
        authentication.requireSignedInUser(priceTables.findPrices),
      )
      ..put(
        '/workspaces/<workspaceId>/price-tables/<priceTableId>/prices/<catalogItemId>',
        authentication.requireSignedInUser(priceTables.setPrice),
      )
      ..get(
        '/workspaces/<workspaceId>/financial-records',
        authentication.requireSignedInUser(financialRecords.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/financial-records',
        authentication.requireSignedInUser(financialRecords.record),
      )
      ..get(
        '/workspaces/<workspaceId>/invoices',
        authentication.requireSignedInUser(invoices.findByWorkspace),
      )
      ..post(
        '/workspaces/<workspaceId>/invoices',
        authentication.requireSignedInUser(invoices.issue),
      )
      ..get(
        '/workspaces/<workspaceId>/invoices/<invoiceId>',
        authentication.requireSignedInUser(invoices.findById),
      );

    return const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(corsHeadersMiddleware(allowedOrigin))
        .addHandler(router.call);
  }
}
