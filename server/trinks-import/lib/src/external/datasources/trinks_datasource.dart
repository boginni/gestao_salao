import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/dto/entities/trinks_client_entity.dart';
import '../../domain/dto/entities/trinks_establishment_entity.dart';
import '../../domain/dto/entities/trinks_product_entity.dart';
import '../../domain/dto/entities/trinks_service_entity.dart';
import '../architecture/data_failures.dart';
import '../dto/models/trinks_client_model.dart';
import '../dto/models/trinks_establishment_model.dart';
import '../dto/models/trinks_product_model.dart';
import '../dto/models/trinks_service_model.dart';

/// Only `GET`s. Trinks allows 60 requests a minute and 5,000 a month per
/// key, so every request waits [delayBetweenRequests], and a 429 waits
/// [waitAfterTooManyRequests] before trying again. Throws
/// `TrinksRequestFailure` for any other answer than 200.
class TrinksDatasource {
  const TrinksDatasource(
    this.client, {
    required this.apiKey,
    this.baseUrl = 'https://api.trinks.com',
    this.pageSize = 50,
    this.delayBetweenRequests = const Duration(milliseconds: 1100),
    this.waitAfterTooManyRequests = const Duration(seconds: 61),
    this.maximumAttempts = 3,
  });

  final http.Client client;

  final String apiKey;

  final String baseUrl;

  /// The most Trinks sends in one page.
  final int pageSize;

  final Duration delayBetweenRequests;

  final Duration waitAfterTooManyRequests;

  final int maximumAttempts;

  Future<List<TrinksEstablishmentEntity>> findEstablishments() async {
    final items = await getAllPages('/v1/estabelecimentos');

    return items.map(TrinksEstablishmentModel.fromJson).toList();
  }

  /// `IncluirDetalhes` brings the CPF; this endpoint names its paging
  /// parameters in capitals.
  Future<List<TrinksClientEntity>> findClients(String establishmentId) async {
    final items = await getAllPages(
      '/v1/clientes',
      establishmentId: establishmentId,
      pageParameterName: 'Page',
      pageSizeParameterName: 'PageSize',
      queryParameters: {'IncluirDetalhes': 'true'},
    );

    return items.map(TrinksClientModel.fromJson).toList();
  }

  /// Only the active ones, as Trinks lists them.
  Future<List<TrinksServiceEntity>> findServices(String establishmentId) async {
    final items = await getAllPages(
      '/v1/servicos',
      establishmentId: establishmentId,
    );

    return items.map(TrinksServiceModel.fromJson).toList();
  }

  /// Only the active ones, as Trinks lists them.
  Future<List<TrinksProductEntity>> findProducts(String establishmentId) async {
    final items = await getAllPages(
      '/v1/produtos',
      establishmentId: establishmentId,
    );

    return items.map(TrinksProductModel.fromJson).toList();
  }

  /// Every page's `data`, following `totalPages`.
  Future<List<Map<String, dynamic>>> getAllPages(
    String path, {
    String establishmentId = '',
    String pageParameterName = 'page',
    String pageSizeParameterName = 'pageSize',
    Map<String, String> queryParameters = const {},
  }) async {
    final items = <Map<String, dynamic>>[];
    var page = 1;
    var totalPages = 1;

    while (page <= totalPages) {
      final body = await getJson(
        Uri.parse('$baseUrl$path').replace(
          queryParameters: {
            ...queryParameters,
            pageParameterName: '$page',
            pageSizeParameterName: '$pageSize',
          },
        ),
        establishmentId: establishmentId,
      );
      final pageItems = body['data'] as List<dynamic>? ?? [];

      items.addAll(pageItems.whereType<Map<String, dynamic>>());
      totalPages = body['totalPages'] as int? ?? 1;
      page++;
    }

    return items;
  }

  Future<Map<String, dynamic>> getJson(
    Uri uri, {
    required String establishmentId,
  }) async {
    final headers = {
      'X-Api-Key': apiKey,
      'Accept': 'application/json',
      if (establishmentId.isNotEmpty) 'estabelecimentoId': establishmentId,
    };

    for (var attempt = 1; attempt <= maximumAttempts; attempt++) {
      await Future<void>.delayed(delayBetweenRequests);
      final response = await client.get(uri, headers: headers);
      final isTooManyRequests = response.statusCode == 429;
      final canTryAgain = attempt < maximumAttempts;

      if (isTooManyRequests && canTryAgain) {
        await Future<void>.delayed(waitAfterTooManyRequests);
        continue;
      }

      if (response.statusCode != 200) {
        throw TrinksRequestFailure(response.statusCode, StackTrace.current);
      }

      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }

    throw TrinksRequestFailure(429, StackTrace.current);
  }
}
