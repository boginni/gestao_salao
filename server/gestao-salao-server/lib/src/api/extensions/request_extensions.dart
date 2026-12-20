import 'package:shelf/shelf.dart';

import '../../domain/dto/entities/user_entity.dart';

const signedInUserContextKey = 'signedInUser';

extension SignedInUserRequestExtension on Request {
  UserEntity get signedInUser => context[signedInUserContextKey]! as UserEntity;

  String get bearerToken {
    final authorization = headers['authorization'] ?? '';
    const prefix = 'Bearer ';
    final hasBearerPrefix = authorization.startsWith(prefix);

    if (hasBearerPrefix == false) {
      return '';
    }

    return authorization.substring(prefix.length).trim();
  }
}
