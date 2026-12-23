import 'package:invoice_gateway_server/invoice_gateway_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  final handler = const ApiKeyController(
    acceptedApiKey: 'the-key',
  ).requireKnownCaller((request) => Response.ok(''));

  Request requestWithKey(String? apiKey) {
    return Request(
      'POST',
      Uri.parse('http://localhost/nfse'),
      headers: {'x-api-key': ?apiKey},
    );
  }

  test(
    'given the accepted key when calling then the request goes through',
    () async {
      final response = await handler(requestWithKey('the-key'));

      expect(response.statusCode, 200);
    },
  );

  test('given a wrong key when calling then it answers 401', () async {
    final response = await handler(requestWithKey('the-kez'));

    expect(response.statusCode, 401);
  });

  test('given a longer key when calling then it answers 401', () async {
    final response = await handler(requestWithKey('the-key-and-more'));

    expect(response.statusCode, 401);
  });

  test('given no key when calling then it answers 401', () async {
    final response = await handler(requestWithKey(null));

    expect(response.statusCode, 401);
  });
}
