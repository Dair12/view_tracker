import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../data/models/library_item.dart';
import '../../data/models/library_status.dart';
import '../../data/models/movie.dart';
import '../list_detail/movie_list_detail.dart';
import '../list_detail/selected_movie_notifier.dart';
import '../widgets/message_view.dart';
import '../widgets/movie_list_item.dart';
import 'library_provider.dart';
import 'library_status_icon.dart';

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
        appBar: AppBar(title: Text(context.l10n.libraryTitle)),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatusFilter(
              selected: filter,
              onSelected: ref.read(libraryFilterProvider.notifier).select,
            ),
            const Divider(),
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
                error: (_, _) => MessageView.error(
                  title: context.l10n.errorLoadLibrary,
                  onRetry: () => ref.invalidate(provider),
                ),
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Widget chip(String label, LibraryStatus? status) => ChoiceChip(
      label: Text(label),
      labelStyle: TextStyle(
        color: selected == status ? colors.onSurface : colors.onSurfaceVariant,
      ),
      backgroundColor: Colors.transparent,
      selectedColor: colors.surfaceContainerHigh,
      selected: selected == status,
      // Tapping the selected chip again keeps it selected.
      onSelected: (_) => onSelected(status),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      child: Row(
        spacing: 2,
        children: [
          chip(context.l10n.filterAll, null),
          for (final status in LibraryStatus.values)
            chip(status.label(context.l10n), status),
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
    final filter = this.filter;
    if (filter != null) {
      return MessageView(
        icon: Icons.video_library_outlined,
        title: context.l10n.libraryEmptyForStatus(filter.label(context.l10n)),
      );
    }
    return MessageView(
      icon: Icons.video_library_outlined,
      title: context.l10n.libraryEmpty,
      body: context.l10n.libraryEmptyHint,
      action: FilledButton.icon(
        onPressed: () => context.go('/home'),
        icon: const Icon(Icons.explore_outlined),
        label: Text(context.l10n.browseMovies),
      ),
    );
  }
}
