import 'member_entity.dart';

class MemberAdditionEntity {
  const MemberAdditionEntity({
    required this.member,
    required this.hasCreatedAccount,
  });

  final MemberEntity member;

  /// The email had no account, so one was created and the person was emailed
  /// a link to set their password.
  final bool hasCreatedAccount;
}
