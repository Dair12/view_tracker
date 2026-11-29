import 'package:dio/dio.dart';

/// Adds the TMDB bearer token to every request.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._token);

  final String _token;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_token.isEmpty) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: const MissingTokenException(),
          message: MissingTokenException.description,
        ),
      );
      return;
    }
    options.headers['Authorization'] = 'Bearer $_token';
    handler.next(options);
  }
}

/// Thrown when the app was started without `TMDB_TOKEN`.
class MissingTokenException implements Exception {
  const MissingTokenException();

  static const String description =
      'TMDB_TOKEN is missing. Run the app with '
      '--dart-define-from-file=env.json';

  @override
  String toString() => description;
}
