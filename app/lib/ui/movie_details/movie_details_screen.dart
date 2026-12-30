import 'dart:ui' show ImageFilter;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../../data/models/movie_detail.dart';
import '../../data/models/movie_genre.dart';
import '../../data/repository/library_repository.dart';
import '../../data/repository/movie_repository.dart';
import '../../di/providers.dart';
import '../library/library_status_icon.dart';
import '../library/library_status_selector.dart';
import '../theme/app_colors.dart';
import '../widgets/movie_poster.dart';
import '../widgets/pill.dart';
import '../widgets/rating_text.dart';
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
    final gutter = onClose == null ? 16.0 : 24.0;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        leading: onClose != null
            ? IconButton(
                tooltip: context.l10n.closeDetails,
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
        title: Text(context.l10n.movieDetails),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: SizedBox(
            height: 3,
            child: details.isLoading
                ? LinearProgressIndicator(
                    semanticsLabel: context.l10n.loadingMovieDetails,
                  )
                : null,
          ),
        ),
      ),
      bottomNavigationBar: movie == null
          ? null
          : _EntryBar(movie: movie, gutter: gutter),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          key: PageStorageKey('movie-details-$movieId'),
          padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 24),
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
                            : context.l10n.errorLoadDetails,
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
    final l10n = context.l10n;
    final textTheme = theme.textTheme;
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
        DefaultTextStyle.merge(
          style: textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          child: Wrap(
            children: [
              Text(
                date == null
                    ? l10n.releaseDateUnavailable
                    : l10n.releasedOn(
                        MaterialLocalizations.of(context).formatFullDate(date),
                      ),
              ),
              if (details != null) ...[
                const ExcludeSemantics(child: Text(' · ')),
                Text(
                  runtime != null && runtime > 0
                      ? l10n.runtimeMinutes(runtime)
                      : l10n.runtimeUnavailable,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(movie.title, style: textTheme.headlineMedium),
        ),
        if (genres.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final genre in genres) Pill(label: genre.name)],
          ),
        ],
        const SizedBox(height: 14),
        _PosterStage(movie: movie),
        const SizedBox(height: 14),
        Pill.rating(
          context,
          label: rating > 0
              ? l10n.tmdbRatingOutOfTen(ratingText(l10n, rating))
              : l10n.notRated,
        ),
        const SizedBox(height: 16),
        _LibraryStatusSection(movie: movie),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(l10n.synopsis, style: textTheme.titleSmall),
        ),
        const SizedBox(height: 4),
        Text(
          synopsis.isEmpty ? l10n.noSynopsis : synopsis,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 15.5,
            color: AppColors.of(context).bodyText,
          ),
        ),
      ],
    );
  }
}

/// The poster in front of a blurred, stretched copy of itself.
class _PosterStage extends StatelessWidget {
  const _PosterStage({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final posterUrl = movie.posterUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: SizedBox(
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (posterUrl != null)
                Positioned.fill(
                  child: ExcludeSemantics(
                    // The blur is drawn once and reused while scrolling.
                    child: RepaintBoundary(
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: 24,
                          sigmaY: 24,
                          tileMode: TileMode.clamp,
                        ),
                        child: CachedNetworkImage(
                          imageUrl: posterUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => const SizedBox.shrink(),
                          errorWidget: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: MoviePoster(movie: movie, width: 158),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lets the user save the movie as Watched, Plan to Watch or Dropped.
/// Tapping the selected status again removes the movie from the library.
class _LibraryStatusSection extends ConsumerWidget {
  const _LibraryStatusSection({required this.movie});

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
            context.l10n.myLibrarySection,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: 8),
        LibraryStatusSelector(
          selected: status,
          // Wait for the first database read so the buttons never show a
          // wrong state.
          onSelected: saved.hasValue || saved.hasError
              ? (tapped) =>
                    _change(context, ref, tapped == status ? null : tapped)
              : null,
        ),
      ],
    );
  }

  /// Saves the movie with [status], or removes it when `null`.
  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    LibraryStatus? status,
  ) async {
    final repository = ref.read(libraryRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;

    String message;
    try {
      if (status == null) {
        await repository.removeEntry(movie.id);
        message = l10n.removedFromLibrary;
      } else {
        await repository.saveMovie(movie, status);
        message = l10n.savedToStatus(status.label(l10n));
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

/// Opens the entry editor; stays at the bottom while the page scrolls.
class _EntryBar extends ConsumerWidget {
  const _EntryBar({required this.movie, required this.gutter});

  final Movie movie;
  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final saved = ref.watch(libraryStatusProvider(movie.id)).value != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 10),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  alignment: AlignmentDirectional.centerStart,
                ),
                onPressed: () => context.pushNamed(
                  'editLibraryEntry',
                  pathParameters: {'id': movie.id.toString()},
                  extra: movie,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.edit_outlined, size: 20),
                    const SizedBox(width: 10),
                    Flexible(
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        child: Text(
                          saved
                              ? context.l10n.editLibraryEntry
                              : context.l10n.addLibraryEntry,
                          key: ValueKey(saved),
                        ),
                      ),
                    ),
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

class _DetailsError extends StatelessWidget {
  const _DetailsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: colors.error),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(message, style: theme.textTheme.bodyMedium),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
