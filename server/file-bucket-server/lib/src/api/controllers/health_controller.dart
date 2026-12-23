import 'package:shelf/shelf.dart';

class HealthController {
  const HealthController();

  Response check(Request request) {
    return Response.ok(
      '{"status":"ok"}',
      headers: {'content-type': 'application/json'},
    );
  }
}
