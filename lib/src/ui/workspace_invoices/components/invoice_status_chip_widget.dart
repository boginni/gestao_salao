import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_status_enum.dart';
import '../extensions/invoice_status_enum_extensions.dart';

class InvoiceStatusChipWidget extends StatelessWidget {
  const InvoiceStatusChipWidget({
    super.key,
    required this.status,
  });

  final InvoiceStatusEnum status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: status.containerColor(colorScheme),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          status.label(context.l10n),
          style: theme.textTheme.labelMedium?.copyWith(
            color: status.onContainerColor(colorScheme),
          ),
        ),
      ),
    );
  }
}
