import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../../data/models/movie_detail.dart';
import '../../data/models/movie_genre.dart';
import '../../data/repository/library_repository.dart';
import '../../data/repository/movie_repository.dart';
import '../../di/providers.dart';
import '../library/library_status_icon.dart';
import '../widgets/movie_poster.dart';
import 'movie_details_provider.dart';

class MovieDetailsScreen extends ConsumerWidget {
  const MovieDetailsScreen({
    super.key,
    required this.movieId,
    this.summary,
    this.onClose,
  });

  final int movieId;
  final Movie? summary;

  /// Set when the screen is a pane beside a list: it shows a Close button
  /// that calls this instead of a Back button.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = movieDetailsProvider(movieId);
    final details = ref.watch(provider);
    final movie = details.value ?? summary;
    final error = details.error;
    final onClose = this.onClose;

    return Scaffold(
      appBar: AppBar(
        leading: onClose != null
            ? IconButton(
                tooltip: 'Close details',
                icon: const Icon(Icons.close),
                onPressed: onClose,
              )
            : BackButton(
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
          key: PageStorageKey('movie-details-$movieId'),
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
        _LibraryStatusSelector(movie: movie),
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

/// Lets the user save the movie as Watched, Plan to Watch or Dropped.
/// Tapping the selected status again removes the movie from the library.
class _LibraryStatusSelector extends ConsumerWidget {
  const _LibraryStatusSelector({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(libraryStatusProvider(movie.id));
    final status = saved.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'My library',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<LibraryStatus>(
            direction:
                MediaQuery.textScalerOf(context).scale(14) > 18 ||
                    MediaQuery.sizeOf(context).width < 340
                ? Axis.vertical
                : Axis.horizontal,
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(48, 48)),
            ),

            segments: [
              for (final option in LibraryStatus.values)
                ButtonSegment(
                  value: option,
                  icon: Icon(option.icon),
                  label: Text(option.label, textAlign: TextAlign.center),
                ),
            ],
            selected: {?status},
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            // Wait for the first database read so the buttons never show a
            // wrong state.
            onSelectionChanged: saved.hasValue || saved.hasError
                ? (selection) => _onSelectionChanged(context, ref, selection)
                : null,
          ),
        ),
        TextButton.icon(
          onPressed: () => context.pushNamed(
            'editLibraryEntry',
            pathParameters: {'id': movie.id.toString()},
            extra: movie,
          ),
          icon: const Icon(Icons.edit_outlined),
          label: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: Text(
              status == null ? 'Add library entry' : 'Edit library entry',
              key: ValueKey(status != null),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onSelectionChanged(
    BuildContext context,
    WidgetRef ref,
    Set<LibraryStatus> selection,
  ) async {
    final repository = ref.read(libraryRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final status = selection.firstOrNull;

    String message;
    try {
      if (status == null) {
        await repository.removeEntry(movie.id);
        message = 'Removed from your library';
      } else {
        await repository.saveMovie(movie, status);
        message = 'Saved to ${status.label}';
      }
    } on LibraryRepositoryException catch (e) {
      message = e.message;
    }
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
