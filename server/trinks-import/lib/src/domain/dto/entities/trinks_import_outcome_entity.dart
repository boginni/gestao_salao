import 'trinks_import_result_enum.dart';
import 'trinks_record_kind_enum.dart';

/// What happened to one record read from Trinks.
class TrinksImportOutcomeEntity {
  const TrinksImportOutcomeEntity({
    required this.kind,
    required this.name,
    required this.result,
    this.reason = '',
  });

  final TrinksRecordKindEnum kind;

  final String name;

  final TrinksImportResultEnum result;

  /// Why it failed; empty otherwise.
  final String reason;
}
