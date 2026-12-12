import 'package:material_ui/material_ui.dart';

import '../../../data/models/movie_discover_option.dart';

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
    if (!valid) return 'Use ${_hint(option.valueType)}.';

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
    final textTheme = Theme.of(context).textTheme;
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
        for (final group in DiscoverOptionGroup.values) ...[
          const SizedBox(height: 16),
          Text(switch (group) {
            DiscoverOptionGroup.release => 'Release, language and country',
            DiscoverOptionGroup.ratings =>
              'Ratings, runtime and certifications',
            DiscoverOptionGroup.credits => 'Credits, companies and keywords',
            DiscoverOptionGroup.availability => 'Streaming availability',
          }, style: textTheme.titleMedium),
          if (group == DiscoverOptionGroup.credits)
            const Text(
              'Use TMDB IDs. A comma means all, and a pipe means any.',
            ),
          if (group == DiscoverOptionGroup.release)
            const Text(
              'Release types: 1 premiere, 2 limited theatrical, 3 theatrical, 4 digital, 5 physical, 6 TV.',
            ),
          for (final option in MovieDiscoverOption.values.where(
            (option) => option.group == group,
          ))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TextFormField(
                controller: controllers[option],
                decoration: InputDecoration(
                  labelText: option.label,
                  hintText: _hint(option.valueType),
                  errorMaxLines: 2,
                ),
                keyboardType: switch (option.valueType) {
                  DiscoverValue.year ||
                  DiscoverValue.count => TextInputType.number,
                  DiscoverValue.rating => const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  DiscoverValue.date => TextInputType.datetime,
                  _ => TextInputType.text,
                },
                validator: (input) => _validate(option, input),
              ),
            ),
        ],
      ],
    );
  }
}

bool _validDate(String value) {
  final date = DateTime.tryParse(value);
  return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) &&
      date != null &&
      date.toIso8601String().startsWith('${value}T');
}

String? _hint(DiscoverValue type) => switch (type) {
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
