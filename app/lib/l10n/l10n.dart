import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Reads the current translations when a message is needed, so an object
/// that outlives a language change still answers in the new language.
typedef L10nReader = AppLocalizations Function();

/// The default [L10nReader] of classes used without the app's providers.
AppLocalizations englishL10n() => lookupAppLocalizations(const Locale('en'));

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
