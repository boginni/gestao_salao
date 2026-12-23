import '../../domain/dto/entities/financial_record_direction_enum.dart';
import '../../domain/dto/entities/financial_record_entity.dart';
import '../../domain/dto/params/financial_record_params.dart';

class FinancialRecordJsonFormat {
  const FinancialRecordJsonFormat();

  Map<String, dynamic> toJson(FinancialRecordEntity record) {
    return {
      'id': record.id,
      'direction': record.direction.name,
      'amountCents': record.amountCents,
      'description': record.description,
      'occurredAt': record.occurredAt.toIso8601String(),
      'createdByEmail': record.createdByEmail,
      'invoiceId': record.invoiceId,
      'invoiceNumber': record.invoiceNumber,
    };
  }

  FinancialRecordParams paramsFromJson(Map<String, dynamic> json) {
    final directionCode = json['direction'];
    final amountCents = json['amountCents'];
    final description = json['description'];

    return FinancialRecordParams(
      direction: FinancialRecordDirectionEnum.values
          .where((direction) => direction.name == directionCode)
          .firstOrNull,
      amountCents: amountCents is int ? amountCents : null,
      description: description is String ? description : '',
    );
  }
}
