import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'controllers/authentication_controller.dart';
import 'controllers/health_controller.dart';
import 'controllers/legal_entities_controller.dart';
import 'controllers/locations_controller.dart';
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
    this.health = const HealthController(),
  });

  final String allowedOrigin;

  final AuthenticationController authentication;

  final WorkspacesController workspaces;

  final MembersController members;

  final LegalEntitiesController legalEntities;

  final LocationsController locations;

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
      );

    return const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(corsHeadersMiddleware(allowedOrigin))
        .addHandler(router.call);
  }
}
