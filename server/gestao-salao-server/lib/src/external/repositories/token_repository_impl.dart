import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/verified_token_entity.dart';
import '../../domain/repositories/token_repository.dart';
import '../datasources/firebase_token_datasource.dart';

class TokenRepositoryImpl implements TokenRepository {
  const TokenRepositoryImpl(this.datasource);

  final FirebaseTokenDatasource datasource;

  @override
  Future<Result<VerifiedTokenEntity>> verify(String token) async {
    try {
      return Result.success(await datasource.verify(token));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
