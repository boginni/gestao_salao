import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// The PDF with print and share, as the platform offers them.
class WorkspaceInvoiceDanfseSuccessComponent extends StatelessWidget {
  const WorkspaceInvoiceDanfseSuccessComponent({
    super.key,
    required this.pdfBytes,
    required this.fileName,
  });

  final Uint8List pdfBytes;

  final String fileName;

  Future<Uint8List> pdfFor(Object pageFormat) async => pdfBytes;

  @override
  Widget build(BuildContext context) {
    return PdfPreview(
      build: pdfFor,
      pdfFileName: fileName,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
    );
  }
}
