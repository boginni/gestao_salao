import 'package:file_bucket_self_hosted/file_bucket_self_hosted.dart';
import 'package:test/test.dart';

void main() {
  const pathFormat = ObjectPathFormat();

  test('given a workspace file path when checked then it is valid', () {
    expect(pathFormat.isValid('workspaces/w-1/files/f-1/original'), isTrue);
  });

  for (final invalidPath in [
    '',
    '/workspaces/w-1',
    'workspaces/../secrets',
    'workspaces//files',
    'workspaces/w 1',
    'workspaces/./files',
  ]) {
    test('given "$invalidPath" when checked then it is refused', () {
      expect(pathFormat.isValid(invalidPath), isFalse);
    });
  }
}
