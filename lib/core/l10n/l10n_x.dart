import 'package:flutter/widgets.dart';
import 'package:open_oar/l10n/app_localizations.dart';

export 'package:open_oar/l10n/app_localizations.dart';

/// Convenience extension on [BuildContext] for accessing localized strings.
extension AppLocalizationsX on BuildContext {
  /// Returns the nearest [AppLocalizations] instance.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
