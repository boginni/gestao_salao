import 'dart:typed_data';

/// A file the user chose on their device, read into memory.
class PickedFileEntity {
  const PickedFileEntity({
    required this.name,
    required this.contentType,
    required this.bytes,
  });

  final String name;

  /// From the name's extension; `application/octet-stream` when unknown.
  final String contentType;

  final Uint8List bytes;
}
