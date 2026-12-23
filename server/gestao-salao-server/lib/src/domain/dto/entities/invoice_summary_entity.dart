import 'invoice_status_enum.dart';

/// One line of the invoice list.
class InvoiceSummaryEntity {
  const InvoiceSummaryEntity({
    required this.id,
    required this.series,
    required this.number,
    required this.status,
    required this.takerName,
    required this.totalCents,
    required this.createdAt,
  });

  final String id;

  final String series;

  final int number;

  final InvoiceStatusEnum status;

  final String takerName;

  final int totalCents;

  final DateTime createdAt;
}
