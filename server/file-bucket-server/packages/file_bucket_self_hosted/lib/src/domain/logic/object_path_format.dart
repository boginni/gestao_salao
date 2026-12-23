/// Paths are kept inside the bucket's folder: no `..`, no empty segments, no
/// leading `/`, nothing but letters, digits, `.`, `_` and `-` in a segment.
class ObjectPathFormat {
  const ObjectPathFormat({this.maxLength = 512});

  final int maxLength;

  bool isValid(String objectPath) {
    final isWithinLength =
        objectPath.isNotEmpty && objectPath.length <= maxLength;

    if (isWithinLength == false) {
      return false;
    }

    final segmentPattern = RegExp(r'^[A-Za-z0-9._-]+$');

    for (final segment in objectPath.split('/')) {
      final isDotSegment = segment == '.' || segment == '..';
      final isAllowedSegment =
          segmentPattern.hasMatch(segment) && isDotSegment == false;

      if (isAllowedSegment == false) {
        return false;
      }
    }

    return true;
  }
}
