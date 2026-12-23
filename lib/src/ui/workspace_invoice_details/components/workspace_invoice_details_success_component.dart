import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_entity.dart';
import 'invoice_event_card.dart';
import 'invoice_summary_component.dart';

class WorkspaceInvoiceDetailsSuccessComponent extends StatelessWidget {
  const WorkspaceInvoiceDetailsSuccessComponent({
    super.key,
    required this.invoice,
    required this.expandedEventIds,
    required this.onToggleEvent,
    required this.onOpenDanfse,
    this.maxWidth = 720,
  });

  final InvoiceEntity invoice;

  final Set<String> expandedEventIds;

  final ValueChanged<String> onToggleEvent;

  final VoidCallback onOpenDanfse;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                InvoiceSummaryComponent(
                  invoice: invoice,
                  onOpenDanfse: onOpenDanfse,
                ),
                const SizedBox(height: 8),
                Text(l10n.history, style: theme.textTheme.titleLarge),
                Text(
                  l10n.each_step_keeps_a_copy_of_the_invoice_as_it_was,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                for (final event in invoice.events)
                  InvoiceEventCard(
                    event: event,
                    isExpanded: expandedEventIds.contains(event.id),
                    onToggle: () => onToggleEvent(event.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
