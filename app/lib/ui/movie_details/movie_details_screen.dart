import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/movie.dart';
import '../../data/models/movie_detail.dart';
import '../../data/repository/movie_repository.dart';
import '../widgets/movie_poster.dart';
import 'movie_details_provider.dart';

class MovieDetailsScreen extends ConsumerWidget {
  const MovieDetailsScreen({super.key, required this.movieId, this.summary});

  final int movieId;
  final Movie? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = movieDetailsProvider(movieId);
    final details = ref.watch(provider);
    final movie = details.value ?? summary;
    final error = details.error;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: const Text('Movie details'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: SizedBox(
            height: 4,
            child: details.isLoading
                ? const LinearProgressIndicator(
                    semanticsLabel: 'Loading movie details',
                  )
                : null,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!details.isLoading && error != null)
                      _DetailsError(
                        message: error is MovieRepositoryException
                            ? error.message
                            : 'Could not load movie details. Please try again.',
                        onRetry: () => ref.invalidate(provider),
                      ),
                    if (movie != null) _MovieDescription(movie: movie),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MovieDescription extends StatelessWidget {
  const _MovieDescription({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final movie = this.movie;
    final details = movie is MovieDetail ? movie : null;
    final date = movie.releaseDateTime;
    final runtime = details?.runtime;
    final genres = details?.genres ?? const <MovieGenre>[];
    final synopsis = movie.overview.trim();
    final rating = movie.voteAverage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(child: MoviePoster(movie: movie, width: 152)),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(movie.title, style: theme.textTheme.headlineMedium),
        ),
        const SizedBox(height: 12),
        Text(
          date == null
              ? 'Release date unavailable'
              : 'Released ${MaterialLocalizations.of(context).formatFullDate(date)}',
        ),
        if (details != null)
          Text(
            runtime != null && runtime > 0
                ? '$runtime min'
                : 'Runtime unavailable',
          ),
        Text(
          rating > 0
              ? 'TMDB rating ${rating.toStringAsFixed(1)} / 10'
              : 'Not yet rated on TMDB',
        ),
        if (genres.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final genre in genres) Chip(label: Text(genre.name)),
            ],
          ),
        ],
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text('Synopsis', style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: 8),
        Text(
          synopsis.isEmpty ? 'No synopsis available.' : synopsis,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _DetailsError extends StatelessWidget {
  const _DetailsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
