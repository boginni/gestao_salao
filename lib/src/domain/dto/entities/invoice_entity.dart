import 'invoice_event_entity.dart';
import 'invoice_status_enum.dart';

/// An invoice is its events; [status] comes from the last one.
class InvoiceEntity {
  const InvoiceEntity({
    required this.id,
    required this.series,
    required this.number,
    required this.status,
    required this.createdAt,
    required this.events,
  });

  final String id;

  final String series;

  final int number;

  final InvoiceStatusEnum status;

  final DateTime createdAt;

  /// Oldest first.
  final List<InvoiceEventEntity> events;
}
