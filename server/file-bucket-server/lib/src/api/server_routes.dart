import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'controllers/health_controller.dart';
import 'controllers/objects_controller.dart';
import 'cors_headers_middleware.dart';

class ServerRoutes {
  const ServerRoutes({
    required this.objects,
    required this.allowedOrigin,
    this.health = const HealthController(),
  });

  final ObjectsController objects;

  final String allowedOrigin;

  final HealthController health;

  Handler get handler {
    final router = Router()
      ..get('/health', health.check)
      ..put('/objects/<objectPath|.+>', objects.put)
      ..get('/objects/<objectPath|.+>', objects.get)
      ..delete('/objects/<objectPath|.+>', objects.delete);

    return const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(corsHeadersMiddleware(allowedOrigin))
        .addHandler(router.call);
  }
}
