import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

const _prefsLanguageKey = 'app_language';

/// Language of the app UI.
final appLocale = ValueNotifier<Locale>(const Locale('de'));

/// Texts for code without a [BuildContext]. Widgets use `context.l10n` so they
/// rebuild when the language changes.
AppLocalizations get l10n => lookupAppLocalizations(appLocale.value);

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Restores the chosen language; without a choice the device language decides.
Future<void> loadAppLocale(Locale deviceLocale) async {
  final prefs = await SharedPreferences.getInstance();
  final code = prefs.getString(_prefsLanguageKey) ?? deviceLocale.languageCode;
  appLocale.value = Locale(code == 'de' ? 'de' : 'en');
}

Future<void> setAppLocale(Locale locale) async {
  appLocale.value = locale;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefsLanguageKey, locale.languageCode);
}

/// Text for an error reported by the Android side, identified by its code.
String platformErrorText(
  AppLocalizations l,
  PlatformException error,
  String fallback,
) {
  final status = error.details ?? '?';
  return switch (error.code) {
    'firmware_page_invalid' => l.errorFirmwarePage,
    'repository_invalid' => l.errorRepository,
    'no_internet' => l.errorNoInternet,
    'no_release' => l.errorNoRelease,
    'release_http' => l.errorReleaseHttp(status),
    'invalid_apk_release' => l.errorInvalidApk,
    'apk_redirect' => l.errorRedirect,
    'apk_incomplete' => l.errorIncomplete,
    'download_location' => l.errorLocation,
    'download_http' => l.errorDownloadHttp(status),
    'too_many_redirects' => l.errorTooManyRedirects,
    'apk_not_newer' => l.errorNotNewer,
    'activity_closed' => l.errorActivityClosed,
    'activity_unavailable' => l.errorActivityUnavailable,
    'activity_blocked' => l.errorActivityBlocked,
    'update_io' => l.errorUpdateIo,
    _ => fallback,
  };
}
