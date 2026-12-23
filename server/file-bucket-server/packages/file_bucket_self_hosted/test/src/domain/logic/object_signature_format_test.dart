import 'package:file_bucket_self_hosted/file_bucket_self_hosted.dart';
import 'package:test/test.dart';

void main() {
  const signatureFormat = ObjectSignatureFormat(signingKey: 'the-key');
  const params = ObjectSignatureParams(
    method: 'PUT',
    objectPath: 'workspaces/w-1/files/f-1/original',
    contentType: 'image/jpeg',
    maxSizeBytes: 1000,
    expiresAtSeconds: 1800000000,
  );

  test('given a signature of the same fields '
      'when checked '
      'then it holds', () {
    final signature = signatureFormat.signatureOf(params);

    expect(signatureFormat.isSignatureOf(params, signature), isTrue);
  });

  test('given a signature for a smaller size '
      'when checked against a larger one '
      'then it fails', () {
    final signature = signatureFormat.signatureOf(params);
    const largerParams = ObjectSignatureParams(
      method: 'PUT',
      objectPath: 'workspaces/w-1/files/f-1/original',
      contentType: 'image/jpeg',
      maxSizeBytes: 1000000,
      expiresAtSeconds: 1800000000,
    );

    expect(signatureFormat.isSignatureOf(largerParams, signature), isFalse);
  });

  test('given another key '
      'when it checks the signature '
      'then it fails', () {
    final signature = signatureFormat.signatureOf(params);
    const otherFormat = ObjectSignatureFormat(signingKey: 'other-key');

    expect(otherFormat.isSignatureOf(params, signature), isFalse);
  });
}
