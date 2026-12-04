import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repository/movie_repository.dart';
import 'home_notifier.dart';
import 'home_state.dart';
import 'widgets/movie_list_item.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeNotifierProvider);
    final notifier = ref.read(homeNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('ViewTracker')),
      body: RefreshIndicator(
        onRefresh: notifier.refresh,
        child: home.when(
          data: (state) => state.movies.isEmpty
              ? const _MessageView(child: Text('No movies found'))
              : _MovieList(state: state, onLoadMore: notifier.loadNextPage),
          error: (error, _) => _ErrorView(
            message: error is MovieRepositoryException
                ? error.message
                : 'Something went wrong. Please try again.',
            onRetry: () => ref.invalidate(homeNotifierProvider),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _MovieList extends StatelessWidget {
  const _MovieList({required this.state, required this.onLoadMore});

  /// Start loading the next page when the user is this close to the end.
  static const _loadMoreThreshold = 600.0;

  final HomeState state;
  final VoidCallback onLoadMore;

  /// Handles both real scrolling ([ScrollUpdateNotification]) and layout
  /// changes ([ScrollMetricsNotification]); the latter covers a first page
  /// too short to fill the screen, where the user cannot scroll at all.
  bool _onNotification(Notification notification) {
    final metrics = switch (notification) {
      ScrollUpdateNotification(depth: 0, :final metrics) => metrics,
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    // After a failure, wait for the user to tap "Retry" instead of
    // re-requesting on every scroll event.
    if (metrics != null &&
        metrics.extentAfter < _loadMoreThreshold &&
        state.loadMoreError == null) {
      onLoadMore();
    }
    return false; // Let the RefreshIndicator see the notifications too.
  }

  @override
  Widget build(BuildContext context) {
    final movies = state.movies;
    return NotificationListener<Notification>(
      onNotification: _onNotification,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        // One extra row at the bottom for the loading / error / end footer.
        itemCount: movies.length + 1,
        itemBuilder: (context, index) {
          if (index == movies.length) {
            return _ListFooter(state: state, onRetry: onLoadMore);
          }

          final movie = movies[index];
          return MovieListItem(
            key: ValueKey(movie.id),
            movie: movie,
            onTap: () => context.pushNamed(
              'movieDetails',
              pathParameters: {'id': movie.id.toString()},
              extra: movie,
            ),
          );
        },
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.onRetry});

  final HomeState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = state.loadMoreError;

    final Widget child;
    if (error != null) {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            error,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      );
    } else if (state.hasMore) {
      // Shown while the next page loads (and briefly before it starts).
      child = const SizedBox.square(
        dimension: 32,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    } else {
      child = Text(
        "You've reached the end",
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Center(child: child),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _MessageView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

/// Centered content that still supports pull-to-refresh.
class _MessageView extends StatelessWidget {
  const _MessageView({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: DefaultTextStyle.merge(
                  style: Theme.of(context).textTheme.titleMedium,
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
