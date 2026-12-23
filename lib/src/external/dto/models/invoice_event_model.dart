import '../../../domain/dto/entities/invoice_event_entity.dart';
import '../../../domain/dto/entities/invoice_event_kind_enum.dart';

class InvoiceEventModel extends InvoiceEventEntity {
  const InvoiceEventModel({
    required super.id,
    required super.sequence,
    required super.kind,
    required super.createdAt,
    required super.createdByEmail,
    required super.data,
    required super.requestBody,
    required super.responseBody,
  });

  /// An unknown kind means this app is older than the server: it reads as
  /// `failed`, which asks someone to look.
  factory InvoiceEventModel.fromJson(Map<String, dynamic> json) {
    return InvoiceEventModel(
      id: json['id'] as String? ?? '',
      sequence: json['sequence'] as int? ?? 0,
      kind:
          InvoiceEventKindEnum.values.asNameMap()[json['kind']] ??
          InvoiceEventKindEnum.failed,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      createdByEmail: json['createdByEmail'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>? ?? {},
      requestBody: json['requestBody'] as String?,
      responseBody: json['responseBody'] as String?,
    );
  }
}
