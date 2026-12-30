import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/app_language.dart';
import '../../data/models/theme_preference.dart';
import '../../di/language_providers.dart';
import '../../di/providers.dart';
import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../widgets/pill_selector.dart';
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
    final l10n = context.l10n;
    final selected = ref.watch(themePreferenceProvider);
    final backgroundAvailable = ref.watch(backgroundSyncAvailableProvider);
    final syncEnabled =
        backgroundAvailable && ref.watch(backgroundSyncProvider);
    final bodyStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.of(context).bodyText);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          _SectionHeader(l10n.appearance),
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
                    title: Text(preference.label(l10n)),
                    subtitle: Text(preference.description(l10n)),
                    secondary: Icon(preference.icon),
                  ),
              ],
            ),
          ),
          const _SectionDivider(),
          _SectionHeader(l10n.languageSection),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: PillSelector<AppLanguage>(
              selected: ref.watch(appLanguageProvider),
              onSelected: (language) => _report(
                context,
                ref.read(appLanguageProvider.notifier).select(language),
              ),
              options: [
                for (final language in AppLanguage.values)
                  PillOption(
                    value: language,
                    // Each language is named in that language, so it can be
                    // found whatever the app shows now.
                    label: switch (language) {
                      AppLanguage.system => l10n.languageSystem,
                      AppLanguage.english => 'English',
                      AppLanguage.russian => 'Русский',
                    },
                  ),
              ],
            ),
          ),
          const _SectionDivider(),
          _SectionHeader(l10n.background),
          if (backgroundAvailable) ...[
            SwitchListTile(
              secondary: const Icon(Icons.sync),
              title: Text(l10n.dailyRefresh),
              subtitle: Text(l10n.dailyRefreshHint),
              value: syncEnabled,
              onChanged: (enabled) => _report(
                context,
                ref.read(backgroundSyncProvider.notifier).setEnabled(enabled),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: Text(l10n.runNow),
              subtitle: Text(l10n.runNowHint),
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
                l10n.androidOnly,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          const _SectionDivider(),
          _SectionHeader(l10n.about),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Row(
              children: [
                Image.asset(
                  'assets/tmdb-logo.png',
                  width: 56,
                  semanticLabel: l10n.tmdbLogo,
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(l10n.tmdbNotice, style: bodyStyle)),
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
