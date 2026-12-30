import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../data/models/movie.dart';
import '../list_detail/movie_list_detail.dart';
import '../list_detail/selected_movie_notifier.dart';
import '../widgets/message_view.dart';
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
    final colors = Theme.of(context).colorScheme;
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    final showProgressBar = state.isLoading && state.movies.isNotEmpty;

    return MovieListDetail(
      pane: MoviePane.search,
      builder: (context, selectedId, onOpen) => Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          toolbarHeight: 60,
          shape: Border(bottom: BorderSide(color: colors.outlineVariant)),
          title: Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: _SearchField(
              controller: _controller,
              onChanged: notifier.onQueryChanged,
              onClear: state.query.isEmpty ? null : _clear,
            ),
          ),
          bottom: showProgressBar
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(3),
                  child: LinearProgressIndicator(),
                )
              : null,
        ),
        body: switch (state) {
          SearchState(query: '') => MessageView(
            icon: Icons.search,
            title: context.l10n.searchHint,
          ),
          SearchState(movies: [], isLoading: true) => const Center(
            child: CircularProgressIndicator(),
          ),
          SearchState(movies: [], error: final String error) =>
            MessageView.error(title: error, onRetry: notifier.retry),
          SearchState(movies: [], :final query) => MessageView(
            icon: Icons.movie_filter_outlined,
            title: context.l10n.searchNoResults(query),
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

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// `null` while there is nothing to clear.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const border = OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.all(Radius.circular(24)),
    );
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: context.l10n.searchMovies,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        prefixIcon: const Icon(Icons.search),
        prefixIconColor: theme.colorScheme.onSurfaceVariant,
        suffixIcon: onClear == null
            ? null
            : IconButton(
                tooltip: context.l10n.clearSearch,
                icon: const Icon(Icons.cancel_outlined),
                onPressed: onClear,
              ),
        suffixIconColor: theme.colorScheme.onSurfaceVariant,
      ),
      onChanged: onChanged,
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
        if (error != null) _ErrorStrip(message: error, onRetry: onRetry),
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

class _ErrorStrip extends StatelessWidget {
  const _ErrorStrip({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: colors.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: colors.error),
              const SizedBox(width: 12),
              Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
              const SizedBox(width: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.surface,
                  foregroundColor: colors.onSurface,
                ),
                onPressed: onRetry,
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
