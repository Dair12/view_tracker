import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/movie.dart';
import '../list_detail/movie_list_detail.dart';
import '../list_detail/selected_movie_notifier.dart';
import '../widgets/movie_list_item.dart';
import 'search_notifier.dart';
import 'search_state.dart';

/// Title search. The screen only forwards the typed text; the debounce and
/// the TMDB request live in [SearchNotifier].
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Restores the text if the screen is rebuilt while the search is kept.
    _controller = TextEditingController(text: ref.read(searchProvider).query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(searchProvider.notifier).onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    final showProgressBar = state.isLoading && state.movies.isNotEmpty;

    return MovieListDetail(
      pane: MoviePane.search,
      builder: (context, selectedId, onOpen) => Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Search movies',
              border: InputBorder.none,
            ),
            onChanged: notifier.onQueryChanged,
          ),
          actions: [
            if (state.query.isNotEmpty)
              IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.clear),
                onPressed: _clear,
              ),
          ],
          bottom: showProgressBar
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(4),
                  child: LinearProgressIndicator(),
                )
              : null,
        ),
        body: switch (state) {
          SearchState(query: '') => const _Message(
            icon: Icons.search,
            text: 'Type a movie title to search',
          ),
          SearchState(movies: [], isLoading: true) => const Center(
            child: CircularProgressIndicator(),
          ),
          SearchState(movies: [], error: final String error) => _ErrorView(
            message: error,
            onRetry: notifier.retry,
          ),
          SearchState(movies: [], :final query) => _Message(
            icon: Icons.movie_filter_outlined,
            text: 'No movies found for "$query"',
          ),
          SearchState(:final movies, :final error) => _Results(
            movies: movies,
            error: error,
            onRetry: notifier.retry,
            selectedId: selectedId,
            onOpen: onOpen,
          ),
        },
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.movies,
    required this.error,
    required this.onRetry,
    required this.selectedId,
    required this.onOpen,
  });

  final List<Movie> movies;

  /// Error of the latest search, shown above the previous results.
  final String? error;
  final VoidCallback onRetry;
  final int? selectedId;
  final ValueChanged<Movie> onOpen;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    return Column(
      children: [
        if (error != null)
          Material(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(error),
              trailing: TextButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MovieListItem(
                key: ValueKey(movie.id),
                movie: movie,
                selected: movie.id == selectedId,
                onTap: () => onOpen(movie),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
