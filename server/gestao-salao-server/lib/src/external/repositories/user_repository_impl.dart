import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/user_entity.dart';
import '../../domain/dto/entities/verified_token_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/postgres_user_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl(this.datasource);

  final PostgresUserDatasource datasource;

  @override
  Future<Result<UserEntity>> saveSignIn(VerifiedTokenEntity token) async {
    try {
      return Result.success(await datasource.saveSignIn(token));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
