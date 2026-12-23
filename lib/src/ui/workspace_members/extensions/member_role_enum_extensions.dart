import 'package:app_l10n/app_l10n.dart';

import '../../../domain/dto/entities/member_role_enum.dart';

extension MemberRoleEnumLabels on MemberRoleEnum {
  String labelIn(AppLocalizations l10n) {
    return switch (this) {
      MemberRoleEnum.owner => l10n.owner,
      MemberRoleEnum.admin => l10n.administrator,
      MemberRoleEnum.worker => l10n.professional,
    };
  }
}
