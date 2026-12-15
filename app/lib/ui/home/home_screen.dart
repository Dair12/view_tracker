import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/movie.dart';
import '../../data/models/movie_discovery.dart';
import '../../data/repository/movie_repository.dart';
import '../list_detail/movie_list_detail.dart';
import '../list_detail/selected_movie_notifier.dart';
import 'home_notifier.dart';
import 'home_state.dart';
import '../widgets/movie_list_item.dart';
import 'widgets/movie_filter_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onResume() {
    final discovery = ref.read(homeDiscoveryProvider);
    ref.read(homeNotifierProvider(discovery).notifier).refreshIfStale();
  }

  Future<void> _showFilters(
    BuildContext context,
    MovieDiscovery discovery,
  ) async {
    final selection = await showModalBottomSheet<MovieDiscovery>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Cover the navigation bar instead of opening inside the Home tab.
      useRootNavigator: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => MovieFilterSheet(discovery: discovery),
    );
    if (context.mounted && selection != null) {
      ref.read(homeDiscoveryProvider.notifier).apply(selection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final discovery = ref.watch(homeDiscoveryProvider);
    final provider = homeNotifierProvider(discovery);
    final home = ref.watch(provider);
    final preview =
        discovery == MovieDiscovery.defaults && home.isLoading && !home.hasValue
        ? ref.watch(cachedPopularPreviewProvider).value
        : null;
    final notifier = ref.read(provider.notifier);
    ref.listen(provider, (_, next) {
      if (next.isLoading || !next.hasValue || !next.hasError) return;
      if (!TickerMode.valuesOf(context).enabled) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Could not refresh movies.'),
            action: SnackBarAction(label: 'Retry', onPressed: notifier.refresh),
          ),
        );
    });

    return MovieListDetail(
      pane: MoviePane.home,
      builder: (context, selectedId, onOpen) => Scaffold(
        appBar: AppBar(
          title: const Text('ViewTracker'),
          actions: [
            IconButton(
              tooltip: 'Search movies',
              icon: const Icon(Icons.search),
              onPressed: () => context.pushNamed('movieSearch'),
            ),
            IconButton(
              tooltip: 'Filter and sort movies',
              icon: const Icon(Icons.tune),
              selectedIcon: const Badge(child: Icon(Icons.tune)),
              isSelected: discovery != MovieDiscovery.defaults,
              onPressed: () => _showFilters(context, discovery),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: notifier.refresh,
          child: home.when(
            skipError: true,
            data: (state) => state.movies.isEmpty
                ? _MessageView(
                    child: Text(
                      discovery == MovieDiscovery.defaults
                          ? 'No movies found'
                          : 'No movies match these filters',
                    ),
                  )
                : _MovieList(
                    key: ValueKey(discovery),
                    state: state,
                    onLoadMore: notifier.loadNextPage,
                    selectedId: selectedId,
                    onOpen: onOpen,
                  ),
            error: (error, _) => _ErrorView(
              message: error is MovieRepositoryException
                  ? error.message
                  : 'Something went wrong. Please try again.',
              onRetry: () => ref.invalidate(provider),
            ),
            loading: () => preview == null
                ? const Center(child: CircularProgressIndicator())
                : _MovieList(
                    key: ValueKey(discovery),
                    state: preview,
                    refreshingCache: true,
                    onLoadMore: notifier.loadNextPage,
                    selectedId: selectedId,
                    onOpen: onOpen,
                  ),
          ),
        ),
      ),
    );
  }
}

class _MovieList extends StatelessWidget {
  const _MovieList({
    super.key,
    required this.state,
    required this.onLoadMore,
    required this.selectedId,
    this.refreshingCache = false,
    required this.onOpen,
  });

  /// Start loading the next page when the user is this close to the end.
  static const _loadMoreThreshold = 600.0;

  final HomeState state;
  final VoidCallback onLoadMore;
  final int? selectedId;
  final bool refreshingCache;
  final ValueChanged<Movie> onOpen;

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
    final cachedAt = state.cachedAt;
    final list = NotificationListener<Notification>(
      onNotification: _onNotification,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        // One extra row at the bottom for the loading / error / end footer.
        itemCount: movies.length + (refreshingCache ? 0 : 1),
        itemBuilder: (context, index) {
          if (index == movies.length) {
            return _ListFooter(state: state, onRetry: onLoadMore);
          }

          final movie = movies[index];
          return MovieListItem(
            key: ValueKey(movie.id),
            movie: movie,
            selected: movie.id == selectedId,
            onTap: () => onOpen(movie),
          );
        },
      ),
    );

    return Column(
      children: [
        if (refreshingCache)
          const LinearProgressIndicator(
            semanticsLabel: 'Refreshing saved movies',
          )
        else if (cachedAt != null)
          _OfflineNotice(cachedAt: cachedAt),
        Expanded(child: list),
      ],
    );
  }
}

/// Tells the user that TMDB could not be reached and the list comes from
/// the copy saved on the device. Pull to refresh to try again.
class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({required this.cachedAt});

  final DateTime cachedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final savedAt =
        '${localizations.formatMediumDate(cachedAt)}, '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(cachedAt))}';

    return Semantics(
      liveRegion: true,
      child: Material(
        color: colors.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.cloud_off, color: colors.onSecondaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Offline. Showing movies saved $savedAt.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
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
