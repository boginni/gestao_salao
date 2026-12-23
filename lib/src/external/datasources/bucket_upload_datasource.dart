import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../dto/models/file_upload_model.dart';

/// Sends bytes to the bucket's signed URL. Its own [dio], without the
/// server's interceptors: the bucket must never get the user's token.
class BucketUploadDatasource {
  const BucketUploadDatasource(this.dio);

  final Dio dio;

  Future<void> send(FileUploadModel fileUpload, Uint8List bytes) async {
    await dio.request<void>(
      fileUpload.uploadUrl,
      data: Stream.fromIterable([bytes]),
      options: Options(
        method: fileUpload.uploadMethod,
        headers: {
          ...fileUpload.uploadHeaders,
          Headers.contentLengthHeader: bytes.length,
        },
      ),
    );
  }
}
