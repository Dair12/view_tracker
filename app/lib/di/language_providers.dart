import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_language.dart';
import '../data/repository/settings_repository.dart';
import '../l10n/l10n.dart';
import 'providers.dart';

/// The language chosen in Settings.
final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

class AppLanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => ref.watch(settingsRepositoryProvider).language;

  /// Applies [language] at once and saves it for the next launch.
  ///
  /// Returns an error message when saving failed; the language still applies
  /// until the app is closed. Returns `null` on success.
  Future<String?> select(AppLanguage language) async {
    if (language == state) return null;
    state = language;
    try {
      await ref.read(settingsRepositoryProvider).setLanguage(language);
      return null;
    } on SettingsRepositoryException catch (e) {
      return e.message;
    }
  }
}

/// The languages set on the device, most preferred first.
final deviceLocalesProvider = NotifierProvider<DeviceLocales, List<Locale>>(
  DeviceLocales.new,
);

class DeviceLocales extends Notifier<List<Locale>> with WidgetsBindingObserver {
  @override
  List<Locale> build() {
    final binding = WidgetsBinding.instance..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return binding.platformDispatcher.locales;
  }

  @override
  void didChangeLocales(List<Locale>? locales) => state = locales ?? const [];
}

/// The translated locale the app uses now.
final appLocaleProvider = Provider<Locale>((ref) {
  final code = ref.watch(appLanguageProvider).code;
  if (code != null) return Locale(code);
  return basicLocaleListResolution(
    ref.watch(deviceLocalesProvider),
    AppLocalizations.supportedLocales,
  );
});

/// Translations for code without a [BuildContext]: repositories, notifiers
/// and the background task. Widgets use `context.l10n`.
final appLocalizationsProvider = Provider<AppLocalizations>(
  (ref) => lookupAppLocalizations(ref.watch(appLocaleProvider)),
);
