import 'package:app_l10n/app_l10n.dart';

import '../../../domain/dto/entities/tax_regime_enum.dart';

extension TaxRegimeEnumLabels on TaxRegimeEnum {
  String labelIn(AppLocalizations l10n) {
    return switch (this) {
      TaxRegimeEnum.mei => l10n.mei,
      TaxRegimeEnum.simplesNacional => l10n.simples_nacional,
      TaxRegimeEnum.lucroPresumido => l10n.lucro_presumido,
      TaxRegimeEnum.lucroReal => l10n.lucro_real,
    };
  }
}
