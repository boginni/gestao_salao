import 'financial_record_entity.dart';

/// The records, the newest first, with what came in and went out in all.
class FinancialSummaryEntity {
  const FinancialSummaryEntity({
    required this.records,
    required this.incomingCents,
    required this.outgoingCents,
  });

  final List<FinancialRecordEntity> records;

  final int incomingCents;

  final int outgoingCents;

  int get balanceCents => incomingCents - outgoingCents;
}
