import '../entities/financial_record_direction_enum.dart';

/// What recording money in or out by hand sends.
class FinancialRecordParams {
  const FinancialRecordParams({
    required this.direction,
    required this.amountCents,
    required this.description,
  });

  /// Null when none was chosen, which is invalid.
  final FinancialRecordDirectionEnum? direction;

  /// Null when it was missing or not a whole number, which is invalid.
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
