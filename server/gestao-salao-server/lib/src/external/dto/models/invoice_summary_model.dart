import '../../../domain/dto/entities/invoice_event_kind_enum.dart';
import '../../../domain/dto/entities/invoice_summary_entity.dart';
import 'invoice_status_model.dart';

class InvoiceSummaryModel extends InvoiceSummaryEntity {
  const InvoiceSummaryModel({
    required super.id,
    required super.series,
    required super.number,
    required super.status,
    required super.takerName,
    required super.totalCents,
    required super.createdAt,
  });

  factory InvoiceSummaryModel.fromColumns(Map<String, dynamic> columns) {
    final lastEventKind =
        InvoiceEventKindEnum.values.asNameMap()[columns['last_event_kind']] ??
        InvoiceEventKindEnum.failed;

    return InvoiceSummaryModel(
      id: columns['id'].toString(),
      series: columns['series'] as String,
      number: columns['number'] as int,
      status: const InvoiceStatusModel().fromLastEventKind(lastEventKind),
      takerName: columns['taker_name'] as String? ?? '',
      totalCents: columns['total_cents'] as int? ?? 0,
      createdAt: columns['created_at'] as DateTime,
    );
  }
}
