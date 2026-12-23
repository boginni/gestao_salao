/// An NFS-e the authority issued.
class NfseEntity {
  const NfseEntity({
    required this.accessKey,
    required this.number,
    required this.processedAt,
    required this.xml,
    required this.danfsePdf,
  });

  /// The chaveAcesso: fifty characters that identify it nationally.
  final String accessKey;

  /// The nNFSe.
  final int number;

  final DateTime processedAt;

  /// The NFS-e itself, as the authority signed it. This is the legal
  /// document; keep it.
  final String xml;

  /// The DANFSe: a printable copy of [xml], with no legal value of its own.
  final List<int> danfsePdf;
}
