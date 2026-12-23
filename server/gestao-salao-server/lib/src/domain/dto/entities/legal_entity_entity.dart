import 'address_entity.dart';
import 'tax_regime_enum.dart';

/// A PJ of a workspace, which can issue its invoices.
class LegalEntityEntity {
  const LegalEntityEntity({
    required this.id,
    required this.cnpj,
    required this.legalName,
    required this.tradeName,
    required this.municipalRegistration,
    required this.municipalityCode,
    required this.taxRegime,
    required this.address,
  });

  final String id;

  /// Fourteen characters, without punctuation.
  final String cnpj;

  /// The razão social.
  final String legalName;

  /// The nome fantasia; may be empty.
  final String tradeName;

  /// The inscrição municipal, which NFS-e needs; may be empty for now.
  final String municipalRegistration;

  /// The city's seven-digit IBGE code, which NFS-e needs; may be empty for
  /// now, and the invoice is then rejected.
  final String municipalityCode;

  final TaxRegimeEnum taxRegime;

  /// Where the CNPJ is registered.
  final AddressEntity address;

  @override
  bool operator ==(Object other) =>
      other is LegalEntityEntity &&
      other.id == id &&
      other.cnpj == cnpj &&
      other.legalName == legalName &&
      other.tradeName == tradeName &&
      other.municipalRegistration == municipalRegistration &&
      other.municipalityCode == municipalityCode &&
      other.taxRegime == taxRegime &&
      other.address == address;

  @override
  int get hashCode => Object.hash(
    id,
    cnpj,
    legalName,
    tradeName,
    municipalRegistration,
    municipalityCode,
    taxRegime,
    address,
  );
}
