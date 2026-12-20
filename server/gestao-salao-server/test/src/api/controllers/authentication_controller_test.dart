import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:gestao_salao_server/src/api/controllers/authentication_controller.dart';
import 'package:gestao_salao_server/src/api/extensions/request_extensions.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/user_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_token_failure.dart';
import 'package:gestao_salao_server/src/domain/repositories/token_repository.dart';
import 'package:gestao_salao_server/src/domain/repositories/user_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart' hide TestFailure;

class MockTokenRepository extends Mock implements TokenRepository {}

class MockUserRepository extends Mock implements UserRepository {}

void main() {
  const verifiedToken = VerifiedTokenEntity(
    firebaseUid: 'firebase-uid',
    email: 'owner@example.com',
  );
  const user = UserEntity(
    id: 'user-id',
    firebaseUid: 'firebase-uid',
    email: 'owner@example.com',
  );

  late MockTokenRepository tokenRepository;
  late MockUserRepository userRepository;
  late Handler handler;

  setUpAll(() {
    registerFallbackValue(verifiedToken);
  });

  setUp(() {
    tokenRepository = MockTokenRepository();
    userRepository = MockUserRepository();
    handler =
        AuthenticationController(
          tokenRepository,
          userRepository,
        ).requireSignedInUser((request) {
          return Response.ok(request.signedInUser.id);
        });
  });

  Request requestWithHeaders(Map<String, String> headers) {
    return Request(
      'GET',
      Uri.parse('http://localhost/workspaces'),
      headers: headers,
    );
  }

  test('given no authorization header '
      'when a request arrives '
      'then answers 401 without checking anything', () async {
    final response = await handler(requestWithHeaders({}));

    expect(response.statusCode, 401);
    verifyNever(() => tokenRepository.verify(any()));
  });

  test('given a token Firebase did not sign '
      'when a request arrives '
      'then answers 401 and saves no user', () async {
    when(() => tokenRepository.verify('bad-token')).thenAnswer(
      (_) async => const Result.failure(InvalidTokenFailure('bad signature')),
    );

    final response = await handler(
      requestWithHeaders({'authorization': 'Bearer bad-token'}),
    );

    expect(response.statusCode, 401);
    verifyNever(() => userRepository.saveSignIn(any()));
  });

  test('given the certificates could not be loaded '
      'when a request arrives '
      'then the error is thrown for the server to report', () async {
    when(
      () => tokenRepository.verify('good-token'),
    ).thenAnswer((_) async => const Result.failure(TestFailure()));

    expect(
      () => handler(requestWithHeaders({'authorization': 'Bearer good-token'})),
      throwsA(isA<TestFailure>()),
    );
  });

  test('given a valid token '
      'when a request arrives '
      'then saves the sign-in and passes the user on', () async {
    when(
      () => tokenRepository.verify('good-token'),
    ).thenAnswer((_) async => const Result.success(verifiedToken));
    when(
      () => userRepository.saveSignIn(verifiedToken),
    ).thenAnswer((_) async => const Result.success(user));

    final response = await handler(
      requestWithHeaders({'authorization': 'Bearer good-token'}),
    );

    expect(response.statusCode, 200);
    expect(await response.readAsString(), 'user-id');
  });
}
