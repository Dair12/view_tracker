import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/movie.dart';
import '../movie_details/movie_details_screen.dart';
import 'selected_movie_notifier.dart';

/// Builds a tab's list. [selectedId] is the movie open beside the list, if
/// any, and [onOpen] opens a movie the user tapped.
typedef MovieListBuilder = Widget Function(
  BuildContext context,
  int? selectedId,
  ValueChanged<Movie> onOpen,
);

/// Adaptive list-detail layout.
///
/// On screens at least [breakpoint] wide (tablets, and most phones in
/// landscape) the list and the details of the tapped movie sit side by
/// side. On narrower screens only the list is shown, and a tapped movie
/// opens `/movies/:id` as a full page.
class MovieListDetail extends ConsumerWidget {
  const MovieListDetail({super.key, required this.pane, required this.builder});

  /// Material's "medium" window width class starts at 600 dp.
  static const breakpoint = 600.0;

  final MoviePane pane;
  final MovieListBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The space the tab really gets, not the window size: they differ in
    // split-screen mode.
    return LayoutBuilder(
      builder: (context, constraints) =>
          _build(context, ref, wide: constraints.maxWidth >= breakpoint),
    );
  }

  Widget _build(BuildContext context, WidgetRef ref, {required bool wide}) {
    final provider = selectedMovieProvider(pane);
    final selected = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    void openDetails(Movie movie) => context.pushNamed(
      'movieDetails',
      pathParameters: {'id': movie.id.toString()},
      extra: movie,
    );

    // Back first closes the open movie, then leaves the tab as usual. A
    // PopScope would not work here: go_router sends Back to the root
    // navigator, not to a tab that cannot pop.
    return BackButtonListener(
      onBackButtonPressed: () async {
        final handle =
            wide &&
            ref.read(provider) != null &&
            // Hidden tabs are kept alive with their tickers off.
            TickerMode.valuesOf(context).enabled &&
            // A different page can be open in the active tab.
            ModalRoute.isCurrentOf(context) == true &&
            // Something (e.g. the filter sheet) is open above the tabs.
            !Navigator.of(context, rootNavigator: true).canPop();
        if (handle) notifier.clear();
        return handle;
      },
      child: Row(
        children: [
          Expanded(
            flex: wide ? 2 : 1,
            child: builder(
              context,
              wide ? selected?.id : null,
              wide ? notifier.select : openDetails,
            ),
          ),
          if (wide) ...[
            const VerticalDivider(width: 1),
            Expanded(
              flex: 3,
              // The list shows the same poster with the same Hero tag.
              child: HeroMode(
                enabled: false,
                child: selected == null
                    ? const _NoSelection()
                    : MovieDetailsScreen(
                        key: ValueKey(selected.id),
                        movieId: selected.id,
                        summary: selected,
                        onClose: notifier.clear,
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoSelection extends StatelessWidget {
  const _NoSelection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.movie_outlined,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                'Select a movie to see its details',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
