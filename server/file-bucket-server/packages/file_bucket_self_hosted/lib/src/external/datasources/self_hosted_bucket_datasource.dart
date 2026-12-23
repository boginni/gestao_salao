import 'package:http/http.dart' as http;

import '../architecture/data_failures.dart';

class SelfHostedBucketDatasource {
  const SelfHostedBucketDatasource(this.client);

  final http.Client client;

  /// A 404 counts as deleted.
  Future<void> delete(Uri signedUrl) async {
    final response = await client.delete(signedUrl);
    final isDeleted = response.statusCode == 204 || response.statusCode == 404;

    if (isDeleted == false) {
      throw SelfHostedBucketRequestFailure(
        response.statusCode,
        StackTrace.current,
      );
    }
  }
}
