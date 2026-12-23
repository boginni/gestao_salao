import '../../../domain/dto/entities/invoice_entity.dart';
import '../../../domain/dto/entities/invoice_status_enum.dart';
import 'invoice_event_model.dart';

class InvoiceModel extends InvoiceEntity {
  const InvoiceModel({
    required super.id,
    required super.series,
    required super.number,
    required super.status,
    required super.createdAt,
    required super.events,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    final events = json['events'] as List<dynamic>? ?? [];

    return InvoiceModel(
      id: json['id'] as String? ?? '',
      series: json['series'] as String? ?? '',
      number: json['number'] as int? ?? 0,
      status:
          InvoiceStatusEnum.values.asNameMap()[json['status']] ??
          InvoiceStatusEnum.failed,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      events: events
          .cast<Map<String, dynamic>>()
          .map(InvoiceEventModel.fromJson)
          .toList(),
    );
  }
}
