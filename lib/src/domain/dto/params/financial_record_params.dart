import '../entities/financial_record_direction_enum.dart';

class FinancialRecordParams {
  const FinancialRecordParams({
    required this.direction,
    required this.amountCents,
    required this.description,
  });

  final FinancialRecordDirectionEnum direction;

  /// Null when what was typed isn't a price, which is invalid.
  final int? amountCents;

  final String description;

  @override
  bool operator ==(Object other) =>
      other is FinancialRecordParams &&
      other.direction == direction &&
      other.amountCents == amountCents &&
      other.description == description;

  @override
  int get hashCode => Object.hash(direction, amountCents, description);
}
