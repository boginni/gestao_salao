import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'controllers/api_key_controller.dart';
import 'controllers/health_controller.dart';
import 'controllers/nfse_controller.dart';

class ServerRoutes {
  const ServerRoutes({
    required this.apiKey,
    required this.nfse,
    this.health = const HealthController(),
  });

  final ApiKeyController apiKey;

  final NfseController nfse;

  final HealthController health;

  Handler get handler {
    final router = Router()
      ..get('/health', health.check)
      ..post('/nfse', apiKey.requireKnownCaller(nfse.issue));

    return const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(router.call);
  }
}
