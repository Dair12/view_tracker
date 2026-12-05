import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/movie_discovery.dart';
import '../home_notifier.dart';

class MovieFilterSheet extends ConsumerStatefulWidget {
  const MovieFilterSheet({super.key, required this.discovery});

  final MovieDiscovery discovery;

  @override
  ConsumerState<MovieFilterSheet> createState() => _MovieFilterSheetState();
}

class _MovieFilterSheetState extends ConsumerState<MovieFilterSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _year;
  late final Set<int> _genreIds;
  late bool _popularOnly;
  late MovieSort _sort;

  @override
  void initState() {
    super.initState();
    final discovery = widget.discovery;
    _year = TextEditingController(text: discovery.releaseYear?.toString());
    _genreIds = {...discovery.genreIds};
    _popularOnly = discovery.popularOnly;
    _sort = discovery.sort;
  }

  @override
  void dispose() {
    _year.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _year.clear();
      _genreIds.clear();
      _popularOnly = false;
      _sort = MovieSort.mostPopular;
    });
    _formKey.currentState!.validate();
  }

  void _apply() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      MovieDiscovery(
        releaseYear: int.tryParse(_year.text.trim()),
        genreIds: _genreIds,
        popularOnly: _popularOnly,
        sort: _sort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final genres = ref.watch(movieGenresProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Filter & sort',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close filters',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InputDecorator(
                        decoration: const InputDecoration(labelText: 'Sort by'),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<MovieSort>(
                            isExpanded: true,
                            value: _sort,
                            items: const [
                              DropdownMenuItem(
                                value: MovieSort.mostPopular,
                                child: Text('Most popular'),
                              ),
                              DropdownMenuItem(
                                value: MovieSort.leastPopular,
                                child: Text('Least popular'),
                              ),
                              DropdownMenuItem(
                                value: MovieSort.newest,
                                child: Text('Newest releases'),
                              ),
                              DropdownMenuItem(
                                value: MovieSort.oldest,
                                child: Text('Oldest releases'),
                              ),
                            ],
                            onChanged: (sort) {
                              if (sort != null) setState(() => _sort = sort);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _year,
                        decoration: const InputDecoration(
                          labelText: 'Release year',
                          hintText: 'Any year',
                          floatingLabelBehavior: FloatingLabelBehavior.always,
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
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Popular movies only'),
                        subtitle: Text(
                          'Top ${MovieDiscovery.popularLimit} matches by TMDB popularity',
                        ),
                        value: _popularOnly,
                        onChanged: (selected) =>
                            setState(() => _popularOnly = selected),
                      ),
                      const SizedBox(height: 12),
                      Text('Genres', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      genres.when(
                        loading: () => const LinearProgressIndicator(
                          semanticsLabel: 'Loading genres',
                        ),
                        error: (_, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Could not load genres.'),
                            TextButton(
                              onPressed: () =>
                                  ref.invalidate(movieGenresProvider),
                              child: const Text('Retry genres'),
                            ),
                          ],
                        ),
                        data: (genres) {
                          if (genres.isEmpty) {
                            return const Text('No genres available.');
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Match any selected genre.'),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  for (final genre in genres)
                                    FilterChip(
                                      label: Text(genre.name),
                                      selected: _genreIds.contains(genre.id),
                                      onSelected: (selected) {
                                        setState(() {
                                          if (selected) {
                                            _genreIds.add(genre.id);
                                          } else {
                                            _genreIds.remove(genre.id);
                                          }
                                        });
                                      },
                                    ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(onPressed: _reset, child: const Text('Reset')),
                FilledButton(onPressed: _apply, child: const Text('Apply')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
