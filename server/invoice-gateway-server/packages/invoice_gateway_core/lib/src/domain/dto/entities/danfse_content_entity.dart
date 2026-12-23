import 'dps_entity.dart';

/// What a DANFSe shows.
class DanfseContentEntity {
  const DanfseContentEntity({
    required this.dps,
    required this.accessKey,
    required this.nfseNumber,
    required this.processedAt,
    required this.isTestOnly,
  });

  final DpsEntity dps;

  final String accessKey;

  final int nfseNumber;

  final DateTime processedAt;

  /// True outside production: the PDF says it has no legal value.
  final bool isTestOnly;
}
