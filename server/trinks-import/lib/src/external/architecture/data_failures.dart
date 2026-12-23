import 'package:error_handler_with_result/error_handler_with_result.dart';

/// Trinks answered with an error, such as 401 for a wrong API key or 429
/// once the month's requests are used up.
class TrinksRequestFailure extends Failure {
  const TrinksRequestFailure(
    this.statusCode, [
    super.stackTrace = StackTrace.empty,
  ]);

  final int statusCode;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'TrinksRequestFailure($statusCode)';
}
