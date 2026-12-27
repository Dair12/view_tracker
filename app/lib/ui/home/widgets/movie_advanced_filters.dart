import 'package:material_ui/material_ui.dart';

import '../../../data/models/movie_discover_option.dart';

/// The fields of each group, line by line; short ones share a line.
const _layout = <DiscoverOptionGroup, List<List<MovieDiscoverOption>>>{
  DiscoverOptionGroup.release: [
    [MovieDiscoverOption.releaseYear],
    [MovieDiscoverOption.primaryFrom, MovieDiscoverOption.primaryTo],
    [MovieDiscoverOption.releaseFrom, MovieDiscoverOption.releaseTo],
    [MovieDiscoverOption.region, MovieDiscoverOption.releaseType],
    [MovieDiscoverOption.language, MovieDiscoverOption.country],
    [MovieDiscoverOption.locale, MovieDiscoverOption.excludedGenres],
  ],
  DiscoverOptionGroup.ratings: [
    [MovieDiscoverOption.minRating, MovieDiscoverOption.maxRating],
    [MovieDiscoverOption.minVotes, MovieDiscoverOption.maxVotes],
    [MovieDiscoverOption.minRuntime, MovieDiscoverOption.maxRuntime],
    [
      MovieDiscoverOption.certification,
      MovieDiscoverOption.certificationCountry,
    ],
    [
      MovieDiscoverOption.minCertification,
      MovieDiscoverOption.maxCertification,
    ],
  ],
  DiscoverOptionGroup.credits: [
    [MovieDiscoverOption.cast, MovieDiscoverOption.crew],
    [MovieDiscoverOption.people],
    [MovieDiscoverOption.companies],
    [MovieDiscoverOption.excludedCompanies],
    [MovieDiscoverOption.keywords, MovieDiscoverOption.excludedKeywords],
  ],
  DiscoverOptionGroup.availability: [
    [MovieDiscoverOption.watchRegion, MovieDiscoverOption.providers],
    [MovieDiscoverOption.excludedProviders],
    [MovieDiscoverOption.monetization],
  ],
};

class MovieAdvancedFilters extends StatelessWidget {
  const MovieAdvancedFilters({
    super.key,
    required this.controllers,
    required this.includeAdult,
    required this.includeVideo,
    required this.onAdultChanged,
    required this.onVideoChanged,
  });

  final Map<MovieDiscoverOption, TextEditingController> controllers;
  final bool includeAdult;
  final bool includeVideo;
  final ValueChanged<bool> onAdultChanged;
  final ValueChanged<bool> onVideoChanged;

  String _value(MovieDiscoverOption option) =>
      option.normalize(controllers[option]!.text);

  String? _validate(MovieDiscoverOption option, String? input) {
    final value = option.normalize(input ?? '');
    if (value.isEmpty) return null;
    final valid = switch (option.valueType) {
      DiscoverValue.text => true,
      DiscoverValue.countryCode ||
      DiscoverValue.languageCode => RegExp(r'^[a-zA-Z]{2}$').hasMatch(value),
      DiscoverValue.locale => RegExp(
        r'^[a-zA-Z]{2}(-[a-zA-Z]{2})?$',
      ).hasMatch(value),
      DiscoverValue.year => RegExp(r'^[1-9]\d{3}$').hasMatch(value),
      DiscoverValue.date => _validDate(value),
      DiscoverValue.rating =>
        (double.tryParse(value) ?? -1) >= 0 &&
            (double.tryParse(value) ?? 11) <= 10,
      DiscoverValue.count =>
        RegExp(r'^\d+$').hasMatch(value) && (int.tryParse(value) ?? -1) >= 0,
      DiscoverValue.ids => RegExp(r'^[1-9]\d*([,|][1-9]\d*)*$').hasMatch(value),
      DiscoverValue.releaseTypes => RegExp(
        r'^[1-6]([,|][1-6])*$',
      ).hasMatch(value),
      DiscoverValue.monetization => RegExp(
        r'^(flatrate|free|ads|rent|buy)([,|](flatrate|free|ads|rent|buy))*$',
      ).hasMatch(value),
    };
    if (!valid) return 'Use ${_expected(option.valueType)}.';

    return switch (option) {
      MovieDiscoverOption.certification ||
      MovieDiscoverOption.minCertification ||
      MovieDiscoverOption.maxCertification
          when _value(MovieDiscoverOption.region).isEmpty =>
        'Set a release region for certification.',
      MovieDiscoverOption.providers ||
      MovieDiscoverOption.excludedProviders ||
      MovieDiscoverOption.monetization
          when _value(MovieDiscoverOption.watchRegion).isEmpty =>
        'Set a streaming region first.',
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final noteStyle = textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // Half-width fields are too narrow for enlarged text.
    final oneColumn = MediaQuery.textScalerOf(context).scale(16) > 21;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Include adult titles'),
          value: includeAdult,
          onChanged: onAdultChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Include videos'),
          value: includeVideo,
          onChanged: onVideoChanged,
        ),
        for (final MapEntry(key: group, value: lines) in _layout.entries) ...[
          const SizedBox(height: 20),
          Text(switch (group) {
            DiscoverOptionGroup.release => 'Release, language and country',
            DiscoverOptionGroup.ratings =>
              'Ratings, runtime and certifications',
            DiscoverOptionGroup.credits => 'Credits, companies and keywords',
            DiscoverOptionGroup.availability => 'Streaming availability',
          }, style: textTheme.titleSmall),
          if (group == DiscoverOptionGroup.credits)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Use TMDB IDs. A comma means all, and a pipe means any.',
                style: noteStyle,
              ),
            ),
          if (group == DiscoverOptionGroup.release)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Release types: 1 premiere, 2 limited theatrical, 3 theatrical, 4 digital, 5 physical, 6 TV.',
                style: noteStyle,
              ),
            ),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: oneColumn
                  ? Column(
                      spacing: 8,
                      children: [for (final option in line) _field(option)],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        for (final option in line)
                          Expanded(child: _field(option)),
                      ],
                    ),
            ),
        ],
      ],
    );
  }

  Widget _field(MovieDiscoverOption option) => TextFormField(
    controller: controllers[option],
    decoration: InputDecoration(
      labelText: option.label,
      hintText: _example(option.valueType),
      errorMaxLines: 3,
    ),
    keyboardType: switch (option.valueType) {
      DiscoverValue.year || DiscoverValue.count => TextInputType.number,
      DiscoverValue.rating => const TextInputType.numberWithOptions(
        decimal: true,
      ),
      DiscoverValue.date => TextInputType.datetime,
      _ => TextInputType.text,
    },
    validator: (input) => _validate(option, input),
  );
}

bool _validDate(String value) {
  final date = DateTime.tryParse(value);
  return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) &&
      date != null &&
      date.toIso8601String().startsWith('${value}T');
}

/// Short example shown inside an empty field.
String? _example(DiscoverValue type) => switch (type) {
  DiscoverValue.text => null,
  DiscoverValue.countryCode => 'US',
  DiscoverValue.languageCode => 'en',
  DiscoverValue.locale => 'en-US',
  DiscoverValue.year => 'Four-digit year',
  DiscoverValue.date => 'YYYY-MM-DD',
  DiscoverValue.rating => '0 to 10',
  DiscoverValue.count => 'Any',
  DiscoverValue.ids => '12|18',
  DiscoverValue.releaseTypes => '2|3',
  DiscoverValue.monetization => 'flatrate, free, ads, rent or buy',
};

/// What a valid value looks like, for the message "Use ...".
String? _expected(DiscoverValue type) => switch (type) {
  DiscoverValue.text => null,
  DiscoverValue.countryCode => 'a country code such as US',
  DiscoverValue.languageCode => 'a language code such as en',
  DiscoverValue.locale => 'a locale such as en-US',
  DiscoverValue.year => 'a four-digit year',
  DiscoverValue.date => 'YYYY-MM-DD',
  DiscoverValue.rating => 'a number from 0 to 10',
  DiscoverValue.count => 'a non-negative whole number',
  DiscoverValue.ids => 'TMDB IDs such as 12|18',
  DiscoverValue.releaseTypes => 'numbers 1–6 such as 2|3',
  DiscoverValue.monetization => 'flatrate, free, ads, rent or buy',
};
