import 'package:error_handler_with_result/error_handler_with_result.dart';

class SelfHostedBucketRequestFailure extends Failure {
  const SelfHostedBucketRequestFailure(
    this.statusCode, [
    super.stackTrace = StackTrace.empty,
  ]);

  final int statusCode;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SelfHostedBucketRequestFailure($statusCode)';
}
