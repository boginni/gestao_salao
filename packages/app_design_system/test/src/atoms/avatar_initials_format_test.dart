import 'package:app_design_system/app_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const initialsFormat = AvatarInitialsFormat();

  test('given a full name '
      'when its initials are taken '
      'then they are the first and last words', () {
    expect(initialsFormat.initialsOf('Ana Maria Souza'), 'AS');
    expect(initialsFormat.initialsOf('ana'), 'A');
  });

  test('given an email '
      'when its initials are taken '
      'then only the part before the @ counts', () {
    expect(initialsFormat.initialsOf('ana.souza@example.com'), 'AS');
  });

  test('given ignored words '
      'when the initials of a company are taken '
      'then those words are skipped', () {
    const companyInitialsFormat = AvatarInitialsFormat(
      ignoredWords: {'ltda'},
    );

    expect(companyInitialsFormat.initialsOf('Salão Bela Ltda'), 'SB');
  });

  test('given a name without words '
      'when its initials are taken '
      'then they are empty', () {
    expect(initialsFormat.initialsOf('  '), isEmpty);
  });
}
