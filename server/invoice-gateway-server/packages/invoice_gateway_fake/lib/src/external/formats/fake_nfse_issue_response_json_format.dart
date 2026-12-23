import 'dart:convert';
import 'dart:io';

import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:xml/xml.dart';

/// Reads the official answer to `POST /nfse`.
class FakeNfseIssueResponseJsonFormat {
  const FakeNfseIssueResponseJsonFormat();

  bool isRejection(Map<String, dynamic> json) => json.containsKey('erros');

  List<AuthorityMessageEntity> errorsOf(Map<String, dynamic> json) {
    final errors = json['erros'];
    final errorList = errors is List ? errors : const [];

    return [
      for (final error in errorList.whereType<Map<String, dynamic>>())
        AuthorityMessageEntity(
          code: '${error['Codigo'] ?? ''}',
          description: '${error['Descricao'] ?? ''}',
          complement: '${error['Complemento'] ?? ''}',
        ),
    ];
  }

  String accessKeyOf(Map<String, dynamic> json) => '${json['chaveAcesso']}';

  DateTime processedAtOf(Map<String, dynamic> json) {
    return DateTime.parse('${json['dataHoraProcessamento']}');
  }

  String nfseXmlOf(Map<String, dynamic> json) {
    final compressedXml = base64Decode('${json['nfseXmlGZipB64']}');

    return utf8.decode(gzip.decode(compressedXml));
  }

  int nfseNumberOf(String nfseXml) {
    final numberElement = XmlDocument.parse(
      nfseXml,
    ).findAllElements('nNFSe').first;

    return int.parse(numberElement.innerText);
  }
}
