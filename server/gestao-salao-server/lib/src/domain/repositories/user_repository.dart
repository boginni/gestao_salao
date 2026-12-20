import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/user_entity.dart';
import '../dto/entities/verified_token_entity.dart';

abstract interface class UserRepository {
  Future<Result<UserEntity>> saveSignIn(VerifiedTokenEntity token);
}
