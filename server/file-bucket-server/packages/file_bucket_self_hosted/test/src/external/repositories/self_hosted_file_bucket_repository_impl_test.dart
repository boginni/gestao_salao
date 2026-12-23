import 'package:file_bucket_core/file_bucket_core.dart';
import 'package:file_bucket_self_hosted/file_bucket_self_hosted.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockSelfHostedBucketDatasource extends Mock
    implements SelfHostedBucketDatasource {}

void main() {
  const signatureFormat = ObjectSignatureFormat(signingKey: 'the-key');
  late MockSelfHostedBucketDatasource datasource;
  late SelfHostedFileBucketRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(Uri()));

  setUp(() {
    datasource = MockSelfHostedBucketDatasource();
    repository = SelfHostedFileBucketRepositoryImpl(
      datasource,
      urlFormat: ObjectUrlFormat(
        bucketUrl: Uri.parse('http://localhost:8070'),
        signatureFormat: signatureFormat,
      ),
      currentTime: () => DateTime.utc(2026, 12, 23, 12),
    );
  });

  test('given a photo of up to 1000 bytes '
      'when an upload is signed '
      'then the URL carries a signature the bucket accepts', () async {
    final result = await repository.signUpload(
      const UploadUrlParams(
        objectPath: 'workspaces/w-1/files/f-1/original',
        contentType: 'image/jpeg',
        maxSizeBytes: 1000,
      ),
    );

    final signedUrl = result.success;
    final query = signedUrl.url.queryParameters;
    final expiresAt = DateTime.utc(2026, 12, 23, 12, 15);
    final signedParams = ObjectSignatureParams(
      method: 'PUT',
      objectPath: 'workspaces/w-1/files/f-1/original',
      contentType: 'image/jpeg',
      maxSizeBytes: 1000,
      expiresAtSeconds: expiresAt.millisecondsSinceEpoch ~/ 1000,
    );

    expect(
      signedUrl.url.path,
      '/objects/workspaces/w-1/files/f-1/original',
    );
    expect(signedUrl.headers, {'content-type': 'image/jpeg'});
    expect(signedUrl.expiresAt, expiresAt);
    expect(
      signatureFormat.isSignatureOf(signedParams, query['signature'] ?? ''),
      isTrue,
    );
  });

  test('given a path that climbs out of the bucket '
      'when a download is signed '
      'then it fails without a URL', () async {
    final result = await repository.signDownload(
      const DownloadUrlParams(
        objectPath: '../etc/passwd',
        contentType: 'text/plain',
      ),
    );

    expect(result.failure, isA<InvalidObjectPathFailure>());
  });

  test('given an object '
      'when it is deleted '
      'then the bucket gets a signed DELETE', () async {
    when(() => datasource.delete(any())).thenAnswer((_) async {});

    final result = await repository.delete('workspaces/w-1/files/f-1/original');

    final sentUrl =
        verify(() => datasource.delete(captureAny())).captured.single as Uri;
    expect(result.isSuccess, isTrue);
    expect(sentUrl.path, '/objects/workspaces/w-1/files/f-1/original');
    expect(sentUrl.queryParameters['signature'], isNotEmpty);
  });
}
