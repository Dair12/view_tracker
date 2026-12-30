import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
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
    final l10n = context.l10n;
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
                    child: Text(
                      l10n.filterAndSort,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.closeFilters,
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
                      Text(l10n.sortBy, style: textTheme.titleSmall),
                      const SizedBox(height: 8),
                      _SortGrid(
                        selected: _sort,
                        onSelected: (sort) => setState(() => _sort = sort),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _year,
                        decoration: InputDecoration(
                          labelText: l10n.releaseYear,
                          hintText: l10n.anyYear,
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final year = (value ?? '').trim();
                          return year.isEmpty ||
                                  RegExp(r'^[1-9]\d{3}$').hasMatch(year)
                              ? null
                              : l10n.enterFourDigitYear;
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.popularOnly),
                        subtitle: Text(
                          l10n.popularOnlyHint(MovieDiscovery.popularLimit),
                        ),
                        value: _popularOnly,
                        onChanged: (selected) =>
                            setState(() => _popularOnly = selected),
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.upcomingMovies, style: textTheme.titleSmall),
                      const SizedBox(height: 8),
                      PillSelector<UpcomingMovies>(
                        options: [
                          for (final mode in UpcomingMovies.values)
                            PillOption(value: mode, label: mode.label(l10n)),
                        ],
                        selected: _upcoming,
                        onSelected: (mode) => setState(() => _upcoming = mode),
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.upcomingHint, style: hintStyle),
                      const SizedBox(height: 16),
                      Text(l10n.genres, style: textTheme.titleSmall),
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
                        title: Text(l10n.advancedFilters),
                        subtitle: Text(
                          l10n.advancedFiltersHint,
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
                      child: Text(l10n.reset),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: FilledButton(
                      onPressed: _apply,
                      child: Text(l10n.apply),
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
        loading: () => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: LinearProgressIndicator(
            semanticsLabel: context.l10n.loadingGenres,
          ),
        ),
        error: (_, _) => Row(
          children: [
            Expanded(
              child: Text(context.l10n.errorLoadGenres, style: hintStyle),
            ),
            TextButton(
              onPressed: () => ref.invalidate(movieGenresProvider),
              child: Text(context.l10n.retryGenres),
            ),
          ],
        ),
        data: (genres) => genres.isEmpty
            ? Text(context.l10n.noGenres, style: hintStyle)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.genresHint, style: hintStyle),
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
                        sort.label(context.l10n),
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
