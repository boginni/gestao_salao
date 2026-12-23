import 'invoice_event_kind_enum.dart';

/// Appended, never changed: who did what and when, with a full copy of the
/// invoice data at that moment and, when the gateway was called, the raw
/// request and response.
class InvoiceEventEntity {
  const InvoiceEventEntity({
    required this.id,
    required this.sequence,
    required this.kind,
    required this.createdAt,
    required this.createdByEmail,
    required this.data,
    required this.requestBody,
    required this.responseBody,
  });

  final String id;

  /// 1 for the first event, then 2, 3…
  final int sequence;

  final InvoiceEventKindEnum kind;

  final DateTime createdAt;

  final String createdByEmail;

  /// The invoice data copy; its schema is in the server's `InvoiceDataFormat`.
  final Map<String, dynamic> data;

  final String? requestBody;

  final String? responseBody;
}
