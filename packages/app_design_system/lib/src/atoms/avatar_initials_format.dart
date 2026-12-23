import 'package:flutter/widgets.dart';

/// The one or two letters an avatar shows for a name: the first letters of
/// its first and last words, so `Ana Maria Souza` is `AS`. Dots, dashes and
/// underscores split words too, which suits emails' first part
/// (`ana.souza` is `AS`). Words in [ignoredWords] (compared in lowercase)
/// are skipped, such as company suffixes.
class AvatarInitialsFormat {
  const AvatarInitialsFormat({this.ignoredWords = const {}});

  final Set<String> ignoredWords;

  static final _wordSeparators = RegExp(r'[\s._\-]+');

  /// Empty when [name] has no letters or digits.
  String initialsOf(String name) {
    final namePart = name.split('@').first;
    final words = namePart
        .split(_wordSeparators)
        .where((word) => word.isNotEmpty)
        .where((word) => ignoredWords.contains(word.toLowerCase()) == false)
        .toList();

    if (words.isEmpty) {
      return '';
    }

    final firstInitial = words.first.characters.first;
    final hasSeveralWords = words.length > 1;
    final lastInitial = hasSeveralWords ? words.last.characters.first : '';

    return '$firstInitial$lastInitial'.toUpperCase();
  }
}
