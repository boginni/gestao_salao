import 'package:shelf/shelf.dart';

/// Browsers upload and download straight from the app, so they ask first.
Middleware corsHeadersMiddleware(String allowedOrigin) {
  final corsHeaders = {
    'access-control-allow-origin': allowedOrigin,
    'access-control-allow-methods': 'GET, PUT, DELETE, OPTIONS',
    'access-control-allow-headers': 'content-type',
  };

  return (innerHandler) {
    return (request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: corsHeaders);
      }

      final response = await innerHandler(request);

      return response.change(headers: corsHeaders);
    };
  };
}
