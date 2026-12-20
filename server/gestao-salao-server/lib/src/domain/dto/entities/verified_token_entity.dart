class VerifiedTokenEntity {
  const VerifiedTokenEntity({
    required this.firebaseUid,
    required this.email,
  });

  final String firebaseUid;

  final String email;
}
