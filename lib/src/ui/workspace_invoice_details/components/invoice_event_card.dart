import 'dart:convert';

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_event_entity.dart';
import '../../../domain/logic/invoice_data_format.dart';
import '../extensions/invoice_event_kind_enum_extensions.dart';
import 'raw_text_block_widget.dart';

/// One step of the history: what happened, when and by whom; opened, the
/// invoice data as it was then and the raw exchange with the gateway.
class InvoiceEventCard extends StatelessWidget {
  const InvoiceEventCard({
    super.key,
    required this.event,
    required this.isExpanded,
    required this.onToggle,
    this.invoiceDataFormat = const InvoiceDataFormat(),
  });

  final InvoiceEventEntity event;

  final bool isExpanded;

  final VoidCallback onToggle;

  final InvoiceDataFormat invoiceDataFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final createdAt = event.createdAt.toLocal();
    final createdOn = localizations.formatMediumDate(createdAt);
    final createdTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(createdAt),
    );
    final rejectionReasons = invoiceDataFormat.rejectionReasons(event.data);
    final requestBody = event.requestBody;
    final responseBody = event.responseBody;

    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            onTap: onToggle,
            leading: CircleAvatar(
              backgroundColor: colorScheme.secondaryContainer,
              foregroundColor: colorScheme.onSecondaryContainer,
              child: Text('${event.sequence}'),
            ),
            title: Row(
              spacing: 8,
              children: [
                Icon(event.kind.icon, size: 20),
                Expanded(child: Text(event.kind.label(l10n))),
              ],
            ),
            subtitle: Text(
              '$createdOn $createdTime · ${event.createdByEmail}',
            ),
            trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
          ),

          for (final rejectionReason in rejectionReasons)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                rejectionReason,
                style: TextStyle(color: colorScheme.error),
              ),
            ),

          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  RawTextBlockWidget(
                    title: l10n.invoice_data_at_this_moment,
                    rawText: jsonEncode(event.data),
                  ),
                  if (requestBody != null)
                    RawTextBlockWidget(
                      title: l10n.sent_to_the_gateway,
                      rawText: requestBody,
                    ),
                  if (responseBody != null)
                    RawTextBlockWidget(
                      title: l10n.answer_from_the_gateway,
                      rawText: responseBody,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
