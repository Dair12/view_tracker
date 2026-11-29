/// Static configuration for the TMDB API.
///
/// The token is injected at build time:
/// `flutter run --dart-define-from-file=env.json`
abstract final class TmdbConfig {
  static const String baseUrl = 'https://api.themoviedb.org/3/';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String token = String.fromEnvironment('TMDB_TOKEN');
}
