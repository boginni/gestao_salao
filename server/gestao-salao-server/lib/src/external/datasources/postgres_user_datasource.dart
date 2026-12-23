import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/user_entity.dart';
import '../../domain/dto/entities/verified_token_entity.dart';
import '../dto/models/user_model.dart';

class PostgresUserDatasource {
  const PostgresUserDatasource(this.database);

  final Session database;

  Future<UserEntity> saveSignIn(VerifiedTokenEntity token) async {
    final rows = await database.execute(
      Sql.named('''
        insert into ac_users (firebase_uid, email)
        values (@firebaseUid, @email)
        on conflict (firebase_uid) do update
          set email = excluded.email, last_seen_at = now()
        returning id, firebase_uid, email
      '''),
      parameters: {
        'firebaseUid': token.firebaseUid,
        'email': token.email,
      },
    );

    return UserModel.fromColumns(rows.single.toColumnMap());
  }
}
