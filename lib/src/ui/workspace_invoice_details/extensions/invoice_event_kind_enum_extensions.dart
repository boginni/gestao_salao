import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_event_kind_enum.dart';

extension InvoiceEventKindEnumExtensions on InvoiceEventKindEnum {
  String label(AppLocalizations l10n) {
    return switch (this) {
      InvoiceEventKindEnum.issueRequested => l10n.sent_to_the_tax_authority,
      InvoiceEventKindEnum.issued => l10n.issued_by_the_tax_authority,
      InvoiceEventKindEnum.rejected => l10n.rejected_by_the_tax_authority,
      InvoiceEventKindEnum.failed => l10n.no_answer_from_the_tax_authority,
    };
  }

  IconData get icon {
    return switch (this) {
      InvoiceEventKindEnum.issueRequested => Icons.outbox_outlined,
      InvoiceEventKindEnum.issued => Icons.task_alt,
      InvoiceEventKindEnum.rejected => Icons.block,
      InvoiceEventKindEnum.failed => Icons.portable_wifi_off,
    };
  }
}
