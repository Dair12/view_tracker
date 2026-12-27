import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/movie_discover_option.dart';
import '../../../data/models/movie_discovery.dart';
import '../../../data/models/movie_genre.dart';
import '../../widgets/pill_selector.dart';
import '../home_notifier.dart';
import '../movie_discovery_ui.dart';
import 'movie_advanced_filters.dart';

class MovieFilterSheet extends ConsumerStatefulWidget {
  const MovieFilterSheet({super.key, required this.discovery});

  final MovieDiscovery discovery;

  @override
  ConsumerState<MovieFilterSheet> createState() => _MovieFilterSheetState();
}

class _MovieFilterSheetState extends ConsumerState<MovieFilterSheet> {
  final _formKey = GlobalKey<FormState>();
  final _advancedFormKey = GlobalKey<FormState>();
  final _advanced = ExpansibleController();
  late final TextEditingController _year;
  late final Map<MovieDiscoverOption, TextEditingController> _options;
  late final Set<int> _genreIds;
  late bool _popularOnly;
  late MovieSort _sort;
  late UpcomingMovies _upcoming;
  late bool _includeAdult;
  late bool _includeVideo;

  @override
  void initState() {
    super.initState();
    final discovery = widget.discovery;
    _year = TextEditingController(text: discovery.releaseYear?.toString());
    _genreIds = {...discovery.genreIds};
    _popularOnly = discovery.popularOnly;
    _sort = discovery.sort;
    _upcoming = discovery.upcoming;
    _includeAdult = discovery.includeAdult;
    _includeVideo = discovery.includeVideo;
    _options = {
      for (final option in MovieDiscoverOption.values)
        option: TextEditingController(text: discovery.options[option]),
    };
  }

  @override
  void dispose() {
    _year.dispose();
    for (final controller in _options.values) {
      controller.dispose();
    }
    _advanced.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _year.clear();
      _genreIds.clear();
      _popularOnly = false;
      _sort = MovieSort.mostPopular;
      _upcoming = UpcomingMovies.include;
      _includeAdult = false;
      _includeVideo = false;
      for (final controller in _options.values) {
        controller.clear();
      }
    });
    _formKey.currentState!.validate();
    _advancedFormKey.currentState?.validate();
  }

  void _apply() {
    if (!_formKey.currentState!.validate()) return;
    if (_advancedFormKey.currentState?.validate() == false) {
      _advanced.expand();
      return;
    }
    Navigator.of(context).pop(
      MovieDiscovery(
        releaseYear: int.tryParse(_year.text.trim()),
        genreIds: _genreIds,
        popularOnly: _popularOnly,
        sort: _sort,
        upcoming: _upcoming,
        includeAdult: _includeAdult,
        includeVideo: _includeVideo,
        options: {
          for (final entry in _options.entries) entry.key: entry.value.text,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final hintStyle = textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Filter & sort', style: textTheme.titleLarge),
                  ),
                  IconButton(
                    tooltip: 'Close filters',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Sort by', style: textTheme.titleSmall),
                      const SizedBox(height: 8),
                      _SortGrid(
                        selected: _sort,
                        onSelected: (sort) => setState(() => _sort = sort),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _year,
                        decoration: const InputDecoration(
                          labelText: 'Release year',
                          hintText: 'Any year',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final year = (value ?? '').trim();
                          return year.isEmpty ||
                                  RegExp(r'^[1-9]\d{3}$').hasMatch(year)
                              ? null
                              : 'Enter a four-digit year.';
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Popular movies only'),
                        subtitle: const Text(
                          'Top ${MovieDiscovery.popularLimit} matches by TMDB popularity',
                        ),
                        value: _popularOnly,
                        onChanged: (selected) =>
                            setState(() => _popularOnly = selected),
                      ),
                      const SizedBox(height: 8),
                      Text('Upcoming movies', style: textTheme.titleSmall),
                      const SizedBox(height: 8),
                      PillSelector<UpcomingMovies>(
                        options: [
                          for (final mode in UpcomingMovies.values)
                            PillOption(value: mode, label: mode.label),
                        ],
                        selected: _upcoming,
                        onSelected: (mode) => setState(() => _upcoming = mode),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Upcoming uses scheduled primary release dates.',
                        style: hintStyle,
                      ),
                      const SizedBox(height: 16),
                      Text('Genres', style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      _genres(hintStyle),
                      const SizedBox(height: 16),
                      const Divider(),
                      ExpansionTile(
                        controller: _advanced,
                        maintainState: true,
                        tilePadding: EdgeInsets.zero,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        textColor: theme.colorScheme.onSurface,
                        iconColor: theme.colorScheme.onSurface,
                        title: const Text('Advanced TMDB filters'),
                        subtitle: Text(
                          'Ratings, credits and availability',
                          style: hintStyle,
                        ),
                        children: [
                          Form(
                            key: _advancedFormKey,
                            child: MovieAdvancedFilters(
                              controllers: _options,
                              includeAdult: _includeAdult,
                              includeVideo: _includeVideo,
                              onAdultChanged: (value) =>
                                  setState(() => _includeAdult = value),
                              onVideoChanged: (value) =>
                                  setState(() => _includeVideo = value),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    flex: 5,
                    child: FilledButton.tonal(
                      onPressed: _reset,
                      child: const Text('Reset'),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: FilledButton(
                      onPressed: _apply,
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genres(TextStyle? hintStyle) => ref
      .watch(movieGenresProvider)
      .when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: LinearProgressIndicator(semanticsLabel: 'Loading genres'),
        ),
        error: (_, _) => Row(
          children: [
            Expanded(child: Text('Could not load genres.', style: hintStyle)),
            TextButton(
              onPressed: () => ref.invalidate(movieGenresProvider),
              child: const Text('Retry genres'),
            ),
          ],
        ),
        data: (genres) => genres.isEmpty
            ? Text('No genres available.', style: hintStyle)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Match any selected genre.', style: hintStyle),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [for (final genre in genres) _genreChip(genre)],
                  ),
                ],
              ),
      );

  Widget _genreChip(MovieGenre genre) {
    final colors = Theme.of(context).colorScheme;
    final selected = _genreIds.contains(genre.id);
    return FilterChip(
      label: Text(genre.name),
      labelStyle: TextStyle(
        color: selected ? colors.onInverseSurface : colors.onSurface,
      ),
      selected: selected,
      onSelected: (selected) => setState(() {
        if (selected) {
          _genreIds.add(genre.id);
        } else {
          _genreIds.remove(genre.id);
        }
      }),
    );
  }
}

/// The four orders as tiles, two in a row.
class _SortGrid extends StatelessWidget {
  const _SortGrid({required this.selected, required this.onSelected});

  final MovieSort selected;
  final ValueChanged<MovieSort> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget row(MovieSort first, MovieSort second) => Row(
      spacing: 8,
      children: [
        for (final sort in [first, second])
          Expanded(
            child: _SortTile(
              sort: sort,
              selected: sort == selected,
              onTap: () => onSelected(sort),
            ),
          ),
      ],
    );

    return Column(
      spacing: 8,
      children: [
        row(MovieSort.mostPopular, MovieSort.leastPopular),
        row(MovieSort.newest, MovieSort.oldest),
      ],
    );
  }
}

class _SortTile extends StatelessWidget {
  const _SortTile({
    required this.sort,
    required this.selected,
    required this.onTap,
  });

  final MovieSort sort;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = selected ? colors.onInverseSurface : colors.onSurface;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: Material(
          color: selected ? colors.inverseSurface : colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(sort.icon, size: 19, color: foreground),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        sort.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: foreground,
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
