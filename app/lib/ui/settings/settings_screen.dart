import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/theme_preference.dart';
import 'theme_notifier.dart';
import 'theme_preference_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _selectTheme(
    BuildContext context,
    WidgetRef ref,
    ThemePreference preference,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref
        .read(themePreferenceProvider.notifier)
        .select(preference);
    if (error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themePreferenceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _SectionHeader('Appearance'),
          RadioGroup<ThemePreference>(
            groupValue: selected,
            onChanged: (preference) {
              if (preference != null) _selectTheme(context, ref, preference);
            },
            child: Column(
              children: [
                for (final preference in ThemePreference.values)
                  RadioListTile<ThemePreference>(
                    value: preference,
                    title: Text(preference.label),
                    subtitle: Text(preference.description),
                    secondary: Icon(preference.icon),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
