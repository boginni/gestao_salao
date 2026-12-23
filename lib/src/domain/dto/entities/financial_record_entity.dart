import 'financial_record_direction_enum.dart';

/// Money that came in or went out. Never edited: a mistake is fixed with a
/// record the other way.
class FinancialRecordEntity {
  const FinancialRecordEntity({
    required this.id,
    required this.direction,
    required this.amountCents,
    required this.description,
    required this.occurredAt,
    required this.createdByEmail,
    required this.invoiceId,
    required this.invoiceNumber,
  });

  final String id;

  final FinancialRecordDirectionEnum direction;

  final int amountCents;

  final String description;

  final DateTime occurredAt;

  final String createdByEmail;

  /// Empty unless an issued invoice created it.
  final String invoiceId;

  /// `1-7` (series and number); empty without an invoice.
  final String invoiceNumber;
}
