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

  /// An unknown direction means this app is older than the server: it reads
  /// as `outgoing`, which never shows more money than there is.
  factory FinancialRecordModel.fromJson(Map<String, dynamic> json) {
    return FinancialRecordModel(
      id: json['id'] as String? ?? '',
      direction:
          FinancialRecordDirectionEnum.values.asNameMap()[json['direction']] ??
          FinancialRecordDirectionEnum.outgoing,
      amountCents: json['amountCents'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      occurredAt:
          DateTime.tryParse(json['occurredAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      createdByEmail: json['createdByEmail'] as String? ?? '',
      invoiceId: json['invoiceId'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String? ?? '',
    );
  }
}
