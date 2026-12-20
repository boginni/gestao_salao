import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';

class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor(this.session);

  final AuthSessionRepository session;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final tokenResult = await session.accessToken();

    if (tokenResult.isFailure) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: tokenResult.failure,
          stackTrace: tokenResult.failure.stackTrace,
        ),
        true,
      );

      return;
    }

    final token = tokenResult.success;

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }
}
