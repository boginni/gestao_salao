import '../../domain/dto/entities/invoice_entity.dart';
import '../../domain/dto/entities/invoice_event_entity.dart';
import '../../domain/dto/entities/invoice_summary_entity.dart';

class InvoiceJsonFormat {
  const InvoiceJsonFormat();

  Map<String, dynamic> summaryToJson(InvoiceSummaryEntity invoice) {
    return {
      'id': invoice.id,
      'series': invoice.series,
      'number': invoice.number,
      'status': invoice.status.name,
      'takerName': invoice.takerName,
      'totalCents': invoice.totalCents,
      'createdAt': invoice.createdAt.toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toJson(InvoiceEntity invoice) {
    return {
      'id': invoice.id,
      'series': invoice.series,
      'number': invoice.number,
      'status': invoice.status.name,
      'createdAt': invoice.createdAt.toUtc().toIso8601String(),
      'events': invoice.events.map(eventToJson).toList(),
    };
  }

  Map<String, dynamic> eventToJson(InvoiceEventEntity event) {
    return {
      'id': event.id,
      'sequence': event.sequence,
      'kind': event.kind.name,
      'createdAt': event.createdAt.toUtc().toIso8601String(),
      'createdByEmail': event.createdByEmail,
      'data': event.data,
      'requestBody': event.requestBody,
      'responseBody': event.responseBody,
    };
  }
}
