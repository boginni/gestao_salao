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

  /// The database only saves known kinds, so an unknown one can't come.
  factory InvoiceEventModel.fromColumns(Map<String, dynamic> columns) {
    return InvoiceEventModel(
      id: columns['id'].toString(),
      sequence: columns['sequence'] as int,
      kind:
          InvoiceEventKindEnum.values.asNameMap()[columns['kind']] ??
          InvoiceEventKindEnum.failed,
      createdAt: columns['created_at'] as DateTime,
      createdByEmail: columns['created_by_email'] as String? ?? '',
      data: columns['data'] as Map<String, dynamic>? ?? {},
      requestBody: columns['request_body'] as String?,
      responseBody: columns['response_body'] as String?,
    );
  }
}
