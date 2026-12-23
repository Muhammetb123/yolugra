import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'generated/app_localizations.dart';
import 'tk_localizations.dart';

export 'generated/app_localizations.dart';

/// Turkmen is the primary language; Russian and English follow.
const supportedLocales = [Locale('tk'), Locale('ru'), Locale('en')];

/// The language of the app until the user chooses another one, whatever the language of the phone.
const defaultLocale = Locale('tk');

/// Turkmen delegates come first: the global Flutter delegates do not support `tk`.
const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  TkMaterialLocalizations.delegate,
  TkCupertinoLocalizations.delegate,
  TkWidgetsLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get languageCode => Localizations.localeOf(this).languageCode;
}
