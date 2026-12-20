import 'package:shelf/shelf.dart';

import '../../domain/failures/invalid_token_failure.dart';
import '../../domain/repositories/token_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../extensions/request_extensions.dart';

class AuthenticationController {
  const AuthenticationController(this.tokenRepository, this.userRepository);

  final TokenRepository tokenRepository;

  final UserRepository userRepository;

  Handler requireSignedInUser(Handler innerHandler) {
    return (request) async {
      final token = request.bearerToken;

      if (token.isEmpty) {
        return Response.unauthorized('');
      }

      final tokenResult = await tokenRepository.verify(token);

      if (tokenResult.isFailure) {
        final isTokenRejected = tokenResult.failure is InvalidTokenFailure;

        if (isTokenRejected) {
          return Response.unauthorized('');
        }

        tokenResult.failure.throwError();
      }

      final userResult = await userRepository.saveSignIn(tokenResult.success);

      if (userResult.isFailure) {
        userResult.failure.throwError();
      }

      return innerHandler(
        request.change(
          context: {signedInUserContextKey: userResult.success},
        ),
      );
    };
  }
}
