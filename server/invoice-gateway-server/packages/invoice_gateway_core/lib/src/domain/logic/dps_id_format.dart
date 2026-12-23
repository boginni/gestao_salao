import '../dto/entities/dps_entity.dart';

/// The official DPS Id: `DPS`, the municipality (7), `2` for a CNPJ, the
/// CNPJ (14), the series (5) and the number (15), zero-padded: 45 characters.
class DpsIdFormat {
  const DpsIdFormat();

  String format(DpsEntity dps) {
    final series = dps.series.padLeft(5, '0');
    final number = '${dps.number}'.padLeft(15, '0');

    return 'DPS${dps.issuingMunicipalityCode}2${dps.provider.cnpj}$series$number';
  }
}
