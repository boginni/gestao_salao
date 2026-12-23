import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/financial_record_direction_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/financial_record_entity.dart';
import 'package:gestao_salao/src/domain/logic/financial_summary_format.dart';

void main() {
  FinancialRecordEntity record(
    FinancialRecordDirectionEnum direction,
    int amountCents,
  ) {
    return FinancialRecordEntity(
      id: '$direction$amountCents',
      direction: direction,
      amountCents: amountCents,
      description: '',
      occurredAt: DateTime.utc(2026, 12, 22),
      createdByEmail: '',
      invoiceId: '',
      invoiceNumber: '',
    );
  }

  test('given 80,00 and 20,00 in and 250,00 out '
      'when they are summed up '
      'then 100,00 came in, 250,00 went out and the balance is -150,00', () {
    const summaryFormat = FinancialSummaryFormat();

    final summary = summaryFormat.summaryOf([
      record(FinancialRecordDirectionEnum.incoming, 8000),
      record(FinancialRecordDirectionEnum.incoming, 2000),
      record(FinancialRecordDirectionEnum.outgoing, 25000),
    ]);

    expect(summary.incomingCents, 10000);
    expect(summary.outgoingCents, 25000);
    expect(summary.balanceCents, -15000);
  });
}
