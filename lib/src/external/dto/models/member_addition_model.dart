import '../../../domain/dto/entities/member_addition_entity.dart';
import 'member_model.dart';

class MemberAdditionModel extends MemberAdditionEntity {
  const MemberAdditionModel({
    required super.member,
    required super.hasCreatedAccount,
  });

  factory MemberAdditionModel.fromJson(Map<String, dynamic> json) {
    return MemberAdditionModel(
      member: MemberModel.fromJson(
        json['member'] as Map<String, dynamic>? ?? {},
      ),
      hasCreatedAccount: json['hasCreatedAccount'] as bool? ?? false,
    );
  }
}
