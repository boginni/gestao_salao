class UserEntity {
  const UserEntity({
    required this.id,
    required this.firebaseUid,
    required this.email,
  });

  final String id;

  final String firebaseUid;

  final String email;
}
