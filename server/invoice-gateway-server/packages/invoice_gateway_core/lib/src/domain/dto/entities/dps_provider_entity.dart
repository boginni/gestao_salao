import 'simples_nacional_status_enum.dart';

/// The prest: the legal entity that provided the service and issues the NFS-e.
class DpsProviderEntity {
  const DpsProviderEntity({
    required this.cnpj,
    required this.municipalRegistration,
    required this.simplesNacionalStatus,
  });

  /// Fourteen characters, without punctuation.
  final String cnpj;

  /// The IM; may be empty.
  final String municipalRegistration;

  final SimplesNacionalStatusEnum simplesNacionalStatus;
}
