import '../dto/entities/danfse_content_entity.dart';

/// Draws the DANFSe, the printable copy of an NFS-e.
abstract interface class DanfseFactory {
  Future<List<int>> createPdf(DanfseContentEntity content);
}
