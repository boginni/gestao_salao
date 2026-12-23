import 'dart:convert';
import 'dart:io';

import 'package:file_bucket_self_hosted/file_bucket_self_hosted.dart';
import 'package:file_bucket_server/file_bucket_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  const signatureFormat = ObjectSignatureFormat(signingKey: 'the-key');
  const objectPath = 'workspaces/w-1/files/f-1/original';
  final now = DateTime.utc(2026, 12, 23, 12);
  final urlFormat = ObjectUrlFormat(
    bucketUrl: Uri.parse('http://localhost'),
    signatureFormat: signatureFormat,
  );
  late Directory storageDirectory;
  late Handler handler;

  setUp(() {
    storageDirectory = Directory.systemTemp.createTempSync('bucket-test-');
    handler = ServerRoutes(
      objects: ObjectsController(
        ObjectStorageRepositoryImpl(
          DiskObjectDatasource(rootDirectory: storageDirectory.path),
        ),
        signatureFormat: signatureFormat,
        currentTime: () => now,
      ),
      allowedOrigin: '*',
    ).handler;
  });

  tearDown(() => storageDirectory.deleteSync(recursive: true));

  Uri signedUrl(String method, {int maxSizeBytes = 0, int minutesLeft = 5}) {
    return urlFormat.urlOf(
      ObjectSignatureParams(
        method: method,
        objectPath: objectPath,
        contentType: method == 'DELETE' ? '' : 'text/plain',
        maxSizeBytes: maxSizeBytes,
        expiresAtSeconds:
            now.add(Duration(minutes: minutesLeft)).millisecondsSinceEpoch ~/
            1000,
      ),
    );
  }

  Future<Response> put(Uri url, String body, {String type = 'text/plain'}) {
    return Future.value(
      handler(
        Request(
          'PUT',
          url,
          body: utf8.encode(body),
          headers: {'content-type': type},
        ),
      ),
    );
  }

  test('given a signed upload '
      'when the body is sent and then downloaded '
      'then the same bytes come back with their type', () async {
    final putResponse = await put(signedUrl('PUT', maxSizeBytes: 100), 'hi');
    final getResponse = await handler(Request('GET', signedUrl('GET')));

    expect(putResponse.statusCode, 204);
    expect(getResponse.statusCode, 200);
    expect(await getResponse.readAsString(), 'hi');
    expect(getResponse.headers['content-type'], 'text/plain');
  });

  test('given an upload signed for 3 bytes '
      'when 5 are sent '
      'then it answers 413 and keeps nothing', () async {
    final putResponse = await put(signedUrl('PUT', maxSizeBytes: 3), 'hello');
    final getResponse = await handler(Request('GET', signedUrl('GET')));

    expect(putResponse.statusCode, 413);
    expect(getResponse.statusCode, 404);
  });

  test('given an expired upload URL '
      'when the body is sent '
      'then it answers 403', () async {
    final url = signedUrl('PUT', maxSizeBytes: 100, minutesLeft: -1);

    final putResponse = await put(url, 'hi');

    expect(putResponse.statusCode, 403);
  });

  test('given an upload signed for text '
      'when it is sent as an image '
      'then it answers 403', () async {
    final url = signedUrl('PUT', maxSizeBytes: 100);

    final putResponse = await put(url, 'hi', type: 'image/png');

    expect(putResponse.statusCode, 403);
  });

  test('given an upload signed for text '
      'when it is sent with a charset '
      'then it is stored', () async {
    final url = signedUrl('PUT', maxSizeBytes: 100);

    final putResponse = await put(url, 'hi', type: 'text/plain; charset=utf-8');

    expect(putResponse.statusCode, 204);
  });

  test('given a download URL '
      'when it is used to upload '
      'then it answers 403', () async {
    final putResponse = await put(signedUrl('GET'), 'hi');

    expect(putResponse.statusCode, 403);
  });

  test('given a stored object '
      'when a signed delete comes '
      'then it is gone', () async {
    await put(signedUrl('PUT', maxSizeBytes: 100), 'hi');

    final deleteResponse = await handler(
      Request('DELETE', signedUrl('DELETE')),
    );
    final getResponse = await handler(Request('GET', signedUrl('GET')));

    expect(deleteResponse.statusCode, 204);
    expect(getResponse.statusCode, 404);
  });
}
