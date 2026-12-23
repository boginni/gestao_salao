import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:trinks_import/trinks_import.dart';

void main() {
  http.Response jsonResponse(Object body, {int statusCode = 200}) {
    return http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      statusCode,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  TrinksDatasource datasourceOver(MockClient client) {
    return TrinksDatasource(
      client,
      apiKey: 'key',
      delayBetweenRequests: Duration.zero,
      waitAfterTooManyRequests: Duration.zero,
    );
  }

  test('given two pages of clients '
      'when the clients are read '
      'then both pages come back, with the key, the establishment and the '
      'details asked for', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      final page = request.url.queryParameters['Page'];

      return jsonResponse({
        'page': int.parse(page ?? '1'),
        'totalPages': 2,
        'data': [
          {
            'nome': page == '1' ? ' Ana Souza ' : 'Bia',
            'email': 'ana@x.com',
            'telefones': [
              {'ddi': '55', 'ddd': '11', 'telefone': '98765-4321'},
            ],
            'clienteDetalhes': {'cpf': '123.456.789-09'},
          },
        ],
      });
    });

    final clients = await datasourceOver(client).findClients('42');

    expect(clients.map((client) => client.name), ['Ana Souza', 'Bia']);
    expect(clients.first.cpf, '12345678909');
    expect(clients.first.phone, '11987654321');
    expect(requests.first.headers['X-Api-Key'], 'key');
    expect(requests.first.headers['estabelecimentoId'], '42');
    expect(requests.first.url.queryParameters['IncluirDetalhes'], 'true');
  });

  test('given a product priced 49.9 with 12 in stock '
      'when the products are read '
      'then it costs 4990 cents and has 12 in stock', () async {
    final client = MockClient((request) async {
      return jsonResponse({
        'totalPages': 1,
        'data': [
          {
            'nome': 'Shampoo',
            'informacoesComplementares': null,
            'precoVenda': 49.9,
            'estoque': {'atual': 12},
          },
        ],
      });
    });

    final products = await datasourceOver(client).findProducts('42');

    expect(products.single.priceCents, 4990);
    expect(products.single.quantityInStock, 12);
    expect(products.single.description, isEmpty);
  });

  test('given Trinks answers 429 once '
      'when the services are read '
      'then it tries again and reads them', () async {
    var requestCount = 0;
    final client = MockClient((request) async {
      requestCount++;

      if (requestCount == 1) {
        return http.Response('', 429);
      }

      return jsonResponse({
        'totalPages': 1,
        'data': [
          {'nome': 'Corte', 'descricao': 'Com lavagem', 'preco': 80},
        ],
      });
    });

    final services = await datasourceOver(client).findServices('42');

    expect(requestCount, 2);
    expect(services.single.priceCents, 8000);
  });

  test('given a wrong API key '
      'when the establishments are read '
      'then it fails with the status Trinks answered', () async {
    final client = MockClient((request) async => http.Response('', 401));

    await expectLater(
      datasourceOver(client).findEstablishments(),
      throwsA(
        isA<TrinksRequestFailure>().having(
          (failure) => failure.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
  });
}
