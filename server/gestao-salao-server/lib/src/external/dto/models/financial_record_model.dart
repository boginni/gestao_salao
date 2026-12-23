import '../../../domain/dto/entities/financial_record_direction_enum.dart';
import '../../../domain/dto/entities/financial_record_entity.dart';

class FinancialRecordModel extends FinancialRecordEntity {
  const FinancialRecordModel({
    required super.id,
    required super.direction,
    required super.amountCents,
    required super.description,
    required super.occurredAt,
    required super.createdByEmail,
    required super.invoiceId,
    required super.invoiceNumber,
  });

  factory FinancialRecordModel.fromColumns(Map<String, dynamic> columns) {
    final invoiceSeries = columns['invoice_series'] as String?;
    final invoiceNumber = columns['invoice_number'] as int?;
    final hasInvoice = invoiceSeries != null && invoiceNumber != null;

    return FinancialRecordModel(
      id: columns['id'].toString(),
      direction: FinancialRecordDirectionEnum.values.byName(
        columns['direction'] as String,
      ),
      amountCents: columns['amount_cents'] as int,
      description: columns['description'] as String,
      occurredAt: (columns['occurred_at'] as DateTime).toUtc(),
      createdByEmail: columns['created_by_email'] as String? ?? '',
      invoiceId: columns['invoice_id']?.toString() ?? '',
      invoiceNumber: hasInvoice ? '$invoiceSeries-$invoiceNumber' : '',
    );
  }
}
