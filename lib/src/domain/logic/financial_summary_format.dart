import '../dto/entities/financial_record_direction_enum.dart';
import '../dto/entities/financial_record_entity.dart';
import '../dto/entities/financial_summary_entity.dart';

class FinancialSummaryFormat {
  const FinancialSummaryFormat();

  FinancialSummaryEntity summaryOf(List<FinancialRecordEntity> records) {
    var incomingCents = 0;
    var outgoingCents = 0;

    for (final record in records) {
      final isIncoming =
          record.direction == FinancialRecordDirectionEnum.incoming;

      if (isIncoming) {
        incomingCents += record.amountCents;
        continue;
      }

      outgoingCents += record.amountCents;
    }

    return FinancialSummaryEntity(
      records: records,
      incomingCents: incomingCents,
      outgoingCents: outgoingCents,
    );
  }
}
