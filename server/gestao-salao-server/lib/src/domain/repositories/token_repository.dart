import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/verified_token_entity.dart';

abstract interface class TokenRepository {
  Future<Result<VerifiedTokenEntity>> verify(String token);
}
