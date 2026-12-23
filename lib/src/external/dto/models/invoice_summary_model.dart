import '../../../domain/dto/entities/invoice_status_enum.dart';
import '../../../domain/dto/entities/invoice_summary_entity.dart';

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

  /// An unknown status means this app is older than the server: it reads as
  /// `failed`, which asks someone to look.
  factory InvoiceSummaryModel.fromJson(Map<String, dynamic> json) {
    return InvoiceSummaryModel(
      id: json['id'] as String? ?? '',
      series: json['series'] as String? ?? '',
      number: json['number'] as int? ?? 0,
      status:
          InvoiceStatusEnum.values.asNameMap()[json['status']] ??
          InvoiceStatusEnum.failed,
      takerName: json['takerName'] as String? ?? '',
      totalCents: json['totalCents'] as int? ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}
