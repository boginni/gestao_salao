import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// A simple DANFSe, close to the national one in what it shows, not yet in
/// its exact layout (NT 008/2026). The built-in fonts only cover Latin-1, so
/// labels avoid other characters.
class DanfsePdfFactoryImpl implements DanfseFactory {
  const DanfsePdfFactoryImpl({
    this.title = 'DANFSe - Documento Auxiliar da NFS-e',
    this.testOnlyWatermark = 'NOT VALID - TEST ONLY',
    this.testOnlyBanner = 'NOT VALID, TEST ONLY - SEM VALOR FISCAL',
  });

  final String title;

  final String testOnlyWatermark;

  final String testOnlyBanner;

  @override
  Future<List<int>> createPdf(DanfseContentEntity content) {
    final document = pw.Document()
      ..addPage(
        pw.Page(
          pageTheme: pw.PageTheme(
            pageFormat: PdfPageFormat.a4,
            buildForeground: (context) => watermarkFor(content),
          ),
          build: (context) => pageFor(content),
        ),
      );

    return document.save();
  }

  pw.Widget watermarkFor(DanfseContentEntity content) {
    if (content.isTestOnly) {
      return pw.Watermark.text(
        testOnlyWatermark,
        style: const pw.TextStyle(
          color: PdfColors.red300,
          fontWeight: pw.FontWeight.bold,
        ),
      );
    }

    return pw.SizedBox();
  }

  pw.Widget pageFor(DanfseContentEntity content) {
    final dps = content.dps;
    final taker = dps.taker;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (content.isTestOnly) bannerFor(testOnlyBanner),
        pw.Text(
          title,
          style: const pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 12),
        sectionFor('NFS-e', {
          'Numero': '${content.nfseNumber}',
          'Chave de acesso': content.accessKey,
          'Processada em': moment(content.processedAt),
          'Competencia': moment(dps.competenceDate).substring(0, 10),
        }),
        sectionFor('Prestador', {
          'CNPJ': dps.provider.cnpj,
          'Inscricao municipal': dps.provider.municipalRegistration,
          'Municipio (IBGE)': dps.issuingMunicipalityCode,
        }),
        sectionFor('Tomador', {
          'Nome': taker?.name ?? 'Nao identificado',
          'CPF': taker?.cpf ?? '',
          'Email': taker?.email ?? '',
        }),
        sectionFor('Servico', {
          'Codigo de tributacao nacional': dps.service.nationalTaxCode,
          'Descricao': dps.service.description,
          'Local da prestacao (IBGE)': dps.service.municipalityCode,
        }),
        sectionFor('Valores', {
          'Valor do servico': money(dps.serviceAmountCents),
        }),
      ],
    );
  }

  pw.Widget bannerFor(String text) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(8),
      color: PdfColors.red,
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(
          color: PdfColors.white,
          fontSize: 16,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget sectionFor(String title, Map<String, String> valuesByLabel) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(border: pw.Border.all()),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),

          for (final label in valuesByLabel.keys)
            pw.Text('$label: ${valuesByLabel[label]}'),
        ],
      ),
    );
  }

  /// `dd/mm/yyyy hh:mm UTC`.
  String moment(DateTime moment) {
    final utc = moment.toUtc();
    final day = '${utc.day}'.padLeft(2, '0');
    final month = '${utc.month}'.padLeft(2, '0');
    final hour = '${utc.hour}'.padLeft(2, '0');
    final minute = '${utc.minute}'.padLeft(2, '0');

    return '$day/$month/${utc.year} $hour:$minute UTC';
  }

  String money(int cents) {
    final reais = cents ~/ 100;
    final centsPart = '${cents % 100}'.padLeft(2, '0');

    return 'R\$ $reais,$centsPart';
  }
}
