import 'dart:convert';
import 'dart:io';

import '../logic/fake_dps_format.dart';
import '../logic/fake_xml_format.dart';
import '../stores/fake_nfse_authority_store.dart';

/// Answers like the national NFS-e API's `POST /nfse`, from memory. The DPS
/// comes as JSON with the official tags, where the official API takes signed
/// XML; the answer has the official fields, with the NFS-e as gzipped, base64
/// XML.
class FakeNfseAuthorityDatasource {
  const FakeNfseAuthorityDatasource(
    this.store, {
    this.dpsFormat = const FakeDpsFormat(),
    this.xmlFormat = const FakeXmlFormat(),
    this.applicationVersion = 'fake-sefin-nacional-0.1.0',
  });

  final FakeNfseAuthorityStore store;

  final FakeDpsFormat dpsFormat;

  final FakeXmlFormat xmlFormat;

  final String applicationVersion;

  Future<Map<String, dynamic>> issue(Map<String, dynamic> dpsJson) async {
    final infDps = dpsFormat.mapAt(dpsJson, 'infDPS');
    final dpsId = '${infDps['@Id']}';
    final processedAt = DateTime.now().toUtc();
    final isDuplicate = store.acceptedDpsIds.contains(dpsId);

    if (isDuplicate) {
      return rejection(dpsId, processedAt, [
        dpsFormat.error(
          'FAKE-100',
          'DPS já recebida: ela gerou uma NFS-e antes.',
        ),
      ]);
    }

    final errors = dpsFormat.findErrors(infDps);

    if (errors.isNotEmpty) {
      return rejection(dpsId, processedAt, errors);
    }

    final cnpj = '${dpsFormat.mapAt(infDps, 'prest')['CNPJ']}';
    final nfseNumber = (store.lastNfseNumberByCnpj[cnpj] ?? 0) + 1;
    final accessKey = accessKeyFor(
      municipalityCode: '${infDps['cLocEmi']}',
      cnpj: cnpj,
      nfseNumber: nfseNumber,
      processedAt: processedAt,
    );
    final nfseXml = xmlFormat.write(
      nfseDocument(dpsJson, accessKey, nfseNumber, processedAt),
    );

    store.acceptedDpsIds.add(dpsId);
    store.lastNfseNumberByCnpj[cnpj] = nfseNumber;

    return {
      'tipoAmbiente': 2,
      'versaoAplicativo': applicationVersion,
      'dataHoraProcessamento': processedAt.toIso8601String(),
      'idDps': dpsId,
      'chaveAcesso': accessKey,
      'nfseXmlGZipB64': base64Encode(gzip.encode(utf8.encode(nfseXml))),
    };
  }

  Map<String, dynamic> rejection(
    String dpsId,
    DateTime processedAt,
    List<Map<String, dynamic>> errors,
  ) {
    return {
      'tipoAmbiente': 2,
      'versaoAplicativo': applicationVersion,
      'dataHoraProcessamento': processedAt.toIso8601String(),
      'idDPS': dpsId,
      'erros': errors,
    };
  }

  /// Shaped like the official 50-character key: municipality, `2` for the
  /// national system, `2` for a CNPJ, the CNPJ, the number, year and month,
  /// a code and a check digit. Here the code repeats the number and the check
  /// digit is always 0.
  String accessKeyFor({
    required String municipalityCode,
    required String cnpj,
    required int nfseNumber,
    required DateTime processedAt,
  }) {
    final year = '${processedAt.year % 100}'.padLeft(2, '0');
    final month = '${processedAt.month}'.padLeft(2, '0');
    final number = '$nfseNumber'.padLeft(13, '0');
    final code = '$nfseNumber'.padLeft(9, '0');

    return '${municipalityCode}22$cnpj$number$year$month${code}0';
  }

  Map<String, dynamic> nfseDocument(
    Map<String, dynamic> dpsJson,
    String accessKey,
    int nfseNumber,
    DateTime processedAt,
  ) {
    return {
      'NFSe': {
        '@xmlns': 'http://www.sped.fazenda.gov.br/nfse',
        '@versao': '1.00',
        'infNFSe': {
          '@Id': 'NFS$accessKey',
          'nNFSe': '$nfseNumber',
          'verAplic': applicationVersion,
          'ambGer': '2',
          'tpEmis': '1',
          'cStat': '100',
          'dhProc': processedAt.toIso8601String(),
          'xOutInf': 'NOT VALID, TEST ONLY - SEM VALOR FISCAL',
          'DPS': {'@versao': '1.00', ...dpsJson},
        },
      },
    };
  }
}
