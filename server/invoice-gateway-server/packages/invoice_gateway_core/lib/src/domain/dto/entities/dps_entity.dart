import 'dps_provider_entity.dart';
import 'dps_service_entity.dart';
import 'dps_taker_entity.dart';

/// A DPS (Declaração de Prestação de Serviço): what the provider declares,
/// and what the authority answers with an NFS-e.
class DpsEntity {
  const DpsEntity({
    required this.series,
    required this.number,
    required this.issuedAt,
    required this.competenceDate,
    required this.issuingMunicipalityCode,
    required this.provider,
    required this.taker,
    required this.service,
    required this.serviceAmountCents,
  });

  /// The serie: up to five digits.
  final String series;

  /// The nDPS: the provider's own sequence within [series]. The same series
  /// and number never issue twice.
  final int number;

  /// The dhEmi.
  final DateTime issuedAt;

  /// The dCompet: the day the service was provided; only the date counts.
  final DateTime competenceDate;

  /// The cLocEmi: IBGE code of the provider's municipality, seven digits.
  final String issuingMunicipalityCode;

  final DpsProviderEntity provider;

  /// Null when the consumer isn't identified.
  final DpsTakerEntity? taker;

  final DpsServiceEntity service;

  /// The vServ.
  final int serviceAmountCents;
}
