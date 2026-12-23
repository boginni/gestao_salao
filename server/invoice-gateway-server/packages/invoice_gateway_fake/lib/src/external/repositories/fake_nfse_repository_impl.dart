import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:invoice_gateway_core/invoice_gateway_core.dart';

import '../datasources/fake_nfse_authority_datasource.dart';
import '../formats/fake_dps_json_format.dart';
import '../formats/fake_nfse_issue_response_json_format.dart';

class FakeNfseRepositoryImpl implements NfseRepository {
  const FakeNfseRepositoryImpl(
    this.datasource,
    this.danfseFactory, {
    this.dpsJsonFormat = const FakeDpsJsonFormat(),
    this.responseJsonFormat = const FakeNfseIssueResponseJsonFormat(),
    this.idFormat = const DpsIdFormat(),
  });

  final FakeNfseAuthorityDatasource datasource;

  final DanfseFactory danfseFactory;

  final FakeDpsJsonFormat dpsJsonFormat;

  final FakeNfseIssueResponseJsonFormat responseJsonFormat;

  final DpsIdFormat idFormat;

  @override
  Future<Result<NfseIssueResponseEntity>> issue(DpsEntity dps) async {
    try {
      final requestJson = dpsJsonFormat.toJson(dps);
      final responseJson = await datasource.issue(requestJson);
      final dpsId = idFormat.format(dps);
      final exchange = AuthorityExchangeEntity(
        request: jsonEncode(requestJson),
        response: jsonEncode(responseJson),
      );

      if (responseJsonFormat.isRejection(responseJson)) {
        return Result.success(
          NfseIssueResponseEntity.rejected(
            dpsId: dpsId,
            exchange: exchange,
            errors: responseJsonFormat.errorsOf(responseJson),
          ),
        );
      }

      final accessKey = responseJsonFormat.accessKeyOf(responseJson);
      final processedAt = responseJsonFormat.processedAtOf(responseJson);
      final nfseXml = responseJsonFormat.nfseXmlOf(responseJson);
      final nfseNumber = responseJsonFormat.nfseNumberOf(nfseXml);
      final danfsePdf = await danfseFactory.createPdf(
        DanfseContentEntity(
          dps: dps,
          accessKey: accessKey,
          nfseNumber: nfseNumber,
          processedAt: processedAt,
          isTestOnly: true,
        ),
      );

      return Result.success(
        NfseIssueResponseEntity.issued(
          dpsId: dpsId,
          exchange: exchange,
          nfse: NfseEntity(
            accessKey: accessKey,
            number: nfseNumber,
            processedAt: processedAt,
            xml: nfseXml,
            danfsePdf: danfsePdf,
          ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
