import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/theme_preference.dart';
import '../../di/providers.dart';
import '../theme/app_colors.dart';
import 'background_sync_notifier.dart';
import 'theme_notifier.dart';
import 'theme_preference_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// Waits for [action] and shows the message it returns, if any.
  Future<void> _report(BuildContext context, Future<String?> action) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await action;
    if (context.mounted && message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(themePreferenceProvider);
    final backgroundAvailable = ref.watch(backgroundSyncAvailableProvider);
    final syncEnabled =
        backgroundAvailable && ref.watch(backgroundSyncProvider);
    final bodyStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: AppColors.of(context).bodyText);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Appearance'),
          RadioGroup<ThemePreference>(
            groupValue: selected,
            onChanged: (preference) {
              if (preference == null) return;
              _report(
                context,
                ref.read(themePreferenceProvider.notifier).select(preference),
              );
            },
            child: Column(
              children: [
                for (final preference in ThemePreference.values)
                  RadioListTile<ThemePreference>(
                    value: preference,
                    controlAffinity: ListTileControlAffinity.trailing,
                    title: Text(preference.label),
                    subtitle: Text(preference.description),
                    secondary: Icon(preference.icon),
                  ),
              ],
            ),
          ),
          const _SectionDivider(),
          const _SectionHeader('Background'),
          if (backgroundAvailable) ...[
            SwitchListTile(
              secondary: const Icon(Icons.sync),
              title: const Text('Daily refresh and reminders'),
              subtitle: const Text(
                'Once a day, when online and the battery is not low: '
                'updates Popular movies and reminds you about Plan to Watch.',
              ),
              value: syncEnabled,
              onChanged: (enabled) => _report(
                context,
                ref.read(backgroundSyncProvider.notifier).setEnabled(enabled),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: const Text('Run now'),
              subtitle: const Text('Start the background refresh right away'),
              enabled: syncEnabled,
              onTap: () => _report(
                context,
                ref.read(backgroundSyncProvider.notifier).runNow(),
              ),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'Daily refresh and reminders are available on Android.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          const _SectionDivider(),
          const _SectionHeader('About'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Row(
              children: [
                Image.asset(
                  'assets/tmdb-logo.png',
                  width: 56,
                  semanticLabel: 'The Movie Database logo',
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'This product uses the TMDB API but is not endorsed or certified by TMDB.',
                    style: bodyStyle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.only(top: 8), child: Divider());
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
