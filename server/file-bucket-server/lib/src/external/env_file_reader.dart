import 'dart:io';

/// Reads `KEY=settingText` lines from a `.env` file, so the server starts the same
/// from a terminal or an IDE. Values already in the process environment win.
class EnvFileReader {
  const EnvFileReader({this.filePath = '.env'});

  final String filePath;

  Map<String, String> readOver(Map<String, String> processEnvironment) {
    final file = File(filePath);
    final isFileMissing = !file.existsSync();

    if (isFileMissing) {
      return processEnvironment;
    }

    return {...parse(file.readAsStringSync()), ...processEnvironment};
  }

  /// Blank lines and `#` comments are skipped; quotes around a value are
  /// removed.
  Map<String, String> parse(String text) {
    final values = <String, String>{};

    for (final rawLine in text.split('\n')) {
      final line = rawLine.trim();
      final isSkipped = line.isEmpty || line.startsWith('#');
      final separatorIndex = line.indexOf('=');

      if (isSkipped || separatorIndex < 1) {
        continue;
      }

      final settingName = line.substring(0, separatorIndex).trim();
      final settingText = line.substring(separatorIndex + 1).trim();
      final isQuoted =
          settingText.length >= 2 &&
          (settingText.startsWith('"') && settingText.endsWith('"') ||
              settingText.startsWith("'") && settingText.endsWith("'"));

      values[settingName] = isQuoted
          ? settingText.substring(1, settingText.length - 1)
          : settingText;
    }

    return values;
  }
}
