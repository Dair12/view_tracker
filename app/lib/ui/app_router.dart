import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models/movie.dart';
import 'home/home_screen.dart';
import 'movie_details/movie_details_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/movies/:id',
        name: 'movieDetails',
        builder: (context, state) {
          final movieId = int.tryParse(state.pathParameters['id'] ?? '');
          if (movieId == null || movieId <= 0) {
            return const _UnknownRoute(message: 'Invalid movie ID.');
          }

          final summary = state.extra;
          return MovieDetailsScreen(
            movieId: movieId,
            summary: summary is Movie && summary.id == movieId ? summary : null,
          );
        },
      ),
    ],
    errorBuilder: (_, _) => const _UnknownRoute(message: 'Page not found.'),
  );
  ref.onDispose(router.dispose);
  return router;
});

class _UnknownRoute extends StatelessWidget {
  const _UnknownRoute({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ViewTracker')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
