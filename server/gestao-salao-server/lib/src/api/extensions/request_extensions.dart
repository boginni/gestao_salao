import 'package:shelf/shelf.dart';

import '../../domain/dto/entities/user_entity.dart';

const signedInUserContextKey = 'signedInUser';

extension SignedInUserRequestExtension on Request {
  UserEntity get signedInUser => context[signedInUserContextKey]! as UserEntity;

  String get bearerToken {
    final authorization = headers['authorization'] ?? '';
    const prefix = 'Bearer ';

    if (!authorization.startsWith(prefix)) {
      return '';
    }

    return authorization.substring(prefix.length).trim();
  }
}
