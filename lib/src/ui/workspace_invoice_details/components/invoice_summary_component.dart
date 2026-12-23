import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_entity.dart';
import '../../../domain/logic/cnpj_format.dart';
import '../../../domain/logic/cpf_format.dart';
import '../../../domain/logic/invoice_data_format.dart';
import '../../../domain/logic/money_format.dart';
import '../../workspace_invoices/components/invoice_status_chip_widget.dart';

/// The invoice as its last event left it.
class InvoiceSummaryComponent extends StatelessWidget {
  const InvoiceSummaryComponent({
    super.key,
    required this.invoice,
    required this.onOpenDanfse,
    this.invoiceDataFormat = const InvoiceDataFormat(),
    this.moneyFormat = const MoneyFormat(),
    this.cpfFormat = const CpfFormat(),
    this.cnpjFormat = const CnpjFormat(),
  });

  final InvoiceEntity invoice;

  final VoidCallback onOpenDanfse;

  final InvoiceDataFormat invoiceDataFormat;

  final MoneyFormat moneyFormat;

  final CpfFormat cpfFormat;

  final CnpjFormat cnpjFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final secondaryStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final invoiceData = invoice.events.lastOrNull?.data ?? const {};
    final takerCpf = invoiceDataFormat.takerCpf(invoiceData);
    final takerName = invoiceDataFormat.takerName(invoiceData);
    final taker = takerCpf.isEmpty
        ? takerName
        : '$takerName · ${cpfFormat.toDisplay(takerCpf)}';
    final issuerCnpj = invoiceDataFormat.issuerCnpj(invoiceData);
    final issuer =
        '${invoiceDataFormat.issuerName(invoiceData)} · '
        '${cnpjFormat.toDisplay(issuerCnpj)}';
    final accessKey = invoiceDataFormat.nfseAccessKey(invoiceData);
    final hasDanfse = invoiceDataFormat.danfsePdf(invoiceData) != null;
    final total = moneyFormat.toDisplay(
      invoiceDataFormat.totalCents(invoiceData),
    );

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    l10n.nfse_x_series_y('${invoice.number}', invoice.series),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                InvoiceStatusChipWidget(status: invoice.status),
              ],
            ),
            Text(total, style: theme.textTheme.headlineSmall),
            Text(invoiceDataFormat.itemNames(invoiceData).join(', ')),
            Text(l10n.client_x(taker), style: secondaryStyle),
            Text(l10n.issued_by_x(issuer), style: secondaryStyle),
            if (accessKey.isNotEmpty)
              SelectableText(
                l10n.access_key_x(accessKey),
                style: secondaryStyle,
              ),
            if (hasDanfse)
              OutlinedButton.icon(
                onPressed: onOpenDanfse,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(l10n.view_danfse),
              ),
          ],
        ),
      ),
    );
  }
}
