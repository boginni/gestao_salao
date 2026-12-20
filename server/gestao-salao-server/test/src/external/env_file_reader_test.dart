import 'package:gestao_salao_server/src/external/env_file_reader.dart';
import 'package:test/test.dart';

void main() {
  const reader = EnvFileReader();

  test('given a .env with comments, blank lines and quotes '
      'when it is parsed '
      'then only the values are kept, unquoted', () {
    final values = reader.parse(
      '# Database\n'
      'DATABASE_PASSWORD=1234\n'
      '\n'
      'FIREBASE_PROJECT_ID="gestao-salao-d8c2a"\n'
      'EMPTY=\n'
      'not a setting\n',
    );

    expect(values, {
      'DATABASE_PASSWORD': '1234',
      'FIREBASE_PROJECT_ID': 'gestao-salao-d8c2a',
      'EMPTY': '',
    });
  });

  test('given the process environment already has a value '
      'when the file is read over it '
      'then the process value wins', () {
    const missingFileReader = EnvFileReader(filePath: 'no-such-file.env');

    final values = missingFileReader.readOver({'PORT': '9090'});

    expect(values, {'PORT': '9090'});
  });
}
