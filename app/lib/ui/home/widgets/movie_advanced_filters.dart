import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../data/models/movie_discover_option.dart';
import '../movie_discovery_ui.dart';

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

  String? _validate(
    AppLocalizations l10n,
    MovieDiscoverOption option,
    String? input,
  ) {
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
    if (!valid) return l10n.useValue(_expected(l10n, option.valueType));

    return switch (option) {
      MovieDiscoverOption.certification ||
      MovieDiscoverOption.minCertification ||
      MovieDiscoverOption.maxCertification
          when _value(MovieDiscoverOption.region).isEmpty =>
        l10n.certificationNeedsRegion,
      MovieDiscoverOption.providers ||
      MovieDiscoverOption.excludedProviders ||
      MovieDiscoverOption.monetization
          when _value(MovieDiscoverOption.watchRegion).isEmpty =>
        l10n.streamingNeedsRegion,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
          title: Text(l10n.includeAdult),
          value: includeAdult,
          onChanged: onAdultChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.includeVideos),
          value: includeVideo,
          onChanged: onVideoChanged,
        ),
        for (final MapEntry(key: group, value: lines) in _layout.entries) ...[
          const SizedBox(height: 20),
          Text(switch (group) {
            DiscoverOptionGroup.release => l10n.groupRelease,
            DiscoverOptionGroup.ratings => l10n.groupRatings,
            DiscoverOptionGroup.credits => l10n.groupCredits,
            DiscoverOptionGroup.availability => l10n.groupAvailability,
          }, style: textTheme.titleSmall),
          if (group == DiscoverOptionGroup.credits)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.creditsHint, style: noteStyle),
            ),
          if (group == DiscoverOptionGroup.release)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.releaseTypesHint, style: noteStyle),
            ),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: oneColumn
                  ? Column(
                      spacing: 8,
                      children: [
                        for (final option in line) _field(l10n, option),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        for (final option in line)
                          Expanded(child: _field(l10n, option)),
                      ],
                    ),
            ),
        ],
      ],
    );
  }

  Widget _field(AppLocalizations l10n, MovieDiscoverOption option) =>
      TextFormField(
        controller: controllers[option],
        decoration: InputDecoration(
          labelText: option.label(l10n),
          hintText: _example(l10n, option.valueType),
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
        validator: (input) => _validate(l10n, option, input),
      );
}

bool _validDate(String value) {
  final date = DateTime.tryParse(value);
  return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) &&
      date != null &&
      date.toIso8601String().startsWith('${value}T');
}

/// Short example shown inside an empty field.
String? _example(AppLocalizations l10n, DiscoverValue type) => switch (type) {
  DiscoverValue.text => null,
  DiscoverValue.countryCode => 'US',
  DiscoverValue.languageCode => 'en',
  DiscoverValue.locale => 'en-US',
  DiscoverValue.year => l10n.exampleYear,
  DiscoverValue.date => l10n.exampleDate,
  DiscoverValue.rating => l10n.exampleRating,
  DiscoverValue.count => l10n.exampleCount,
  DiscoverValue.ids => '12|18',
  DiscoverValue.releaseTypes => '2|3',
  DiscoverValue.monetization => l10n.monetizationValues,
};

/// What a valid value looks like, for the message "Use ...".
String _expected(AppLocalizations l10n, DiscoverValue type) => switch (type) {
  DiscoverValue.text => '',
  DiscoverValue.countryCode => l10n.expectedCountry,
  DiscoverValue.languageCode => l10n.expectedLanguage,
  DiscoverValue.locale => l10n.expectedLocale,
  DiscoverValue.year => l10n.expectedYear,
  DiscoverValue.date => l10n.expectedDate,
  DiscoverValue.rating => l10n.expectedRating,
  DiscoverValue.count => l10n.expectedCount,
  DiscoverValue.ids => l10n.expectedIds,
  DiscoverValue.releaseTypes => l10n.expectedReleaseTypes,
  DiscoverValue.monetization => l10n.monetizationValues,
};
