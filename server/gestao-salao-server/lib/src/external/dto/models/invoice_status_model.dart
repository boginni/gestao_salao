import '../../../domain/dto/entities/invoice_event_kind_enum.dart';
import '../../../domain/dto/entities/invoice_status_enum.dart';

/// An invoice's status is what its last event says.
class InvoiceStatusModel {
  const InvoiceStatusModel();

  InvoiceStatusEnum fromLastEventKind(InvoiceEventKindEnum kind) {
    return switch (kind) {
      InvoiceEventKindEnum.issueRequested => InvoiceStatusEnum.issuing,
      InvoiceEventKindEnum.issued => InvoiceStatusEnum.issued,
      InvoiceEventKindEnum.rejected => InvoiceStatusEnum.rejected,
      InvoiceEventKindEnum.failed => InvoiceStatusEnum.failed,
    };
  }
}
