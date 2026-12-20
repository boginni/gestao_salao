import '../../../domain/dto/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.firebaseUid,
    required super.email,
  });

  factory UserModel.fromColumns(Map<String, dynamic> columns) {
    return UserModel(
      id: columns['id'].toString(),
      firebaseUid: columns['firebase_uid'] as String,
      email: columns['email'] as String,
    );
  }
}
