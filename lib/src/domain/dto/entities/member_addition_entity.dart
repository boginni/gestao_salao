import 'member_entity.dart';

class MemberAdditionEntity {
  const MemberAdditionEntity({
    required this.member,
    required this.hasCreatedAccount,
  });

  final MemberEntity member;

  /// The email had no account, so the server created one and emailed the
  /// person a link to set their password.
  final bool hasCreatedAccount;
}
