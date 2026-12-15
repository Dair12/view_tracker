import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/library_item.dart';
import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../list_detail/movie_list_detail.dart';
import '../list_detail/selected_movie_notifier.dart';
import '../widgets/movie_list_item.dart';
import 'library_provider.dart';

/// The user's saved movies, filtered by library status.
class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(libraryFilterProvider);
    final provider = libraryItemsProvider(filter);
    final items = ref.watch(provider);

    return MovieListDetail(
      pane: MoviePane.library,
      builder: (context, selectedId, onOpen) => Scaffold(
        appBar: AppBar(title: const Text('My Library')),
        body: Column(
          children: [
            _StatusFilter(
              selected: filter,
              onSelected: ref.read(libraryFilterProvider.notifier).select,
            ),
            Expanded(
              child: items.when(
                data: (items) => items.isEmpty
                    ? _EmptyView(filter: filter)
                    : _LibraryList(
                        key: ValueKey(filter),
                        items: items,
                        selectedId: selectedId,
                        onOpen: onOpen,
                      ),
                error: (_, _) =>
                    _ErrorView(onRetry: () => ref.invalidate(provider)),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onSelected});

  final LibraryStatus? selected;
  final ValueChanged<LibraryStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, LibraryStatus? status) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected == status,
        // Tapping the selected chip again keeps it selected.
        onSelected: (_) => onSelected(status),
      ),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          chip('All', null),
          for (final status in LibraryStatus.values) chip(status.label, status),
        ],
      ),
    );
  }
}

class _LibraryList extends StatelessWidget {
  const _LibraryList({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onOpen,
  });

  final List<LibraryItem> items;
  final int? selectedId;
  final ValueChanged<Movie> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return MovieListItem(
          key: ValueKey(item.movie.id),
          movie: item.movie,
          status: item.status,
          personalRating: item.personalRating,
          note: item.note,
          selected: item.movie.id == selectedId,
          onTap: () => onOpen(item.movie),
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.filter});

  final LibraryStatus? filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filter = this.filter;

    return _CenteredMessage(
      children: [
        Icon(
          Icons.video_library_outlined,
          size: 48,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text(
          filter == null
              ? 'No saved movies yet'
              : 'No movies in ${filter.label}',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (filter == null) ...[
          const SizedBox(height: 8),
          Text(
            'Open a movie and choose Watched, Plan to Watch or Dropped.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.go('/home'),
            icon: const Icon(Icons.explore_outlined),
            label: const Text('Browse movies'),
          ),
        ],
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _CenteredMessage(
      children: [
        Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
        const SizedBox(height: 16),
        Text(
          'Could not load your library. Please try again.',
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
    );
  }
}

/// Centered column that scrolls when the screen is too short for it.
class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
