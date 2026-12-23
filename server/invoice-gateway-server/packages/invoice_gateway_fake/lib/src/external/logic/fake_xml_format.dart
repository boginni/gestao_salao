/// Writes official-tag JSON as XML: a key starting with `@` is an attribute,
/// a map is an element with children, anything else an element with text.
class FakeXmlFormat {
  const FakeXmlFormat();

  String write(Map<String, dynamic> document) {
    final buffer = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8"?>')
      ..write('<!-- NOT VALID, TEST ONLY: written by a fake authority -->');

    for (final tag in document.keys) {
      writeElement(buffer, tag, document[tag]);
    }

    return buffer.toString();
  }

  void writeElement(StringBuffer buffer, String tag, Object? content) {
    final isText = content is! Map<String, dynamic>;

    if (isText) {
      buffer.write('<$tag>${escape('$content')}</$tag>');

      return;
    }

    buffer.write('<$tag');

    for (final attributeTag in content.keys.where(isAttribute)) {
      buffer.write(
        ' ${attributeTag.substring(1)}="${escape('${content[attributeTag]}')}"',
      );
    }

    buffer.write('>');

    for (final childTag in content.keys.where(isChild)) {
      writeElement(buffer, childTag, content[childTag]);
    }

    buffer.write('</$tag>');
  }

  bool isAttribute(String jsonKey) => jsonKey.startsWith('@');

  bool isChild(String jsonKey) => jsonKey.startsWith('@') == false;

  String escape(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
  }
}
