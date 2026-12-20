enum MemberRoleEnum {
  owner,
  admin,
  worker;

  bool get canManageMembers => this == owner || this == admin;

  /// `owner` comes only from creating the workspace.
  bool get canBeGivenToNewMembers => this == admin || this == worker;
}
