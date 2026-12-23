import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_status_enum.dart';

extension InvoiceStatusEnumExtensions on InvoiceStatusEnum {
  String label(AppLocalizations l10n) {
    return switch (this) {
      InvoiceStatusEnum.issuing => l10n.issuing,
      InvoiceStatusEnum.issued => l10n.issued,
      InvoiceStatusEnum.rejected => l10n.rejected,
      InvoiceStatusEnum.failed => l10n.not_confirmed,
    };
  }

  /// Rejected and not confirmed need someone to look, so they stand out.
  Color containerColor(ColorScheme colorScheme) {
    return switch (this) {
      InvoiceStatusEnum.issuing => colorScheme.secondaryContainer,
      InvoiceStatusEnum.issued => colorScheme.primaryContainer,
      InvoiceStatusEnum.rejected => colorScheme.errorContainer,
      InvoiceStatusEnum.failed => colorScheme.errorContainer,
    };
  }

  Color onContainerColor(ColorScheme colorScheme) {
    return switch (this) {
      InvoiceStatusEnum.issuing => colorScheme.onSecondaryContainer,
      InvoiceStatusEnum.issued => colorScheme.onPrimaryContainer,
      InvoiceStatusEnum.rejected => colorScheme.onErrorContainer,
      InvoiceStatusEnum.failed => colorScheme.onErrorContainer,
    };
  }
}
