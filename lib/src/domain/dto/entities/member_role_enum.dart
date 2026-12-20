enum MemberRoleEnum {
  owner,
  admin,
  worker;

  /// `owner` comes only from creating the workspace.
  static const givenToNewMembers = [admin, worker];
}
