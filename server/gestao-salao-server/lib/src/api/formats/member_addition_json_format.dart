import '../../domain/dto/entities/member_addition_entity.dart';
import 'member_json_format.dart';

class MemberAdditionJsonFormat {
  const MemberAdditionJsonFormat({
    this.memberJsonFormat = const MemberJsonFormat(),
  });

  final MemberJsonFormat memberJsonFormat;

  Map<String, dynamic> toJson(MemberAdditionEntity addition) {
    return {
      'member': memberJsonFormat.toJson(addition.member),
      'hasCreatedAccount': addition.hasCreatedAccount,
    };
  }
}
