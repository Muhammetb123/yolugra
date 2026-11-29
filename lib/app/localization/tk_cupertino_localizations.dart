// Cupertino strings in Turkmen.

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'tk_date_symbols.dart';

/// Cupertino strings in Turkmen.
class TkCupertinoLocalizations extends CupertinoLocalizationEn {
  TkCupertinoLocalizations()
    : super(
        localeName: tkLocaleName,
        fullYearFormat: intl.DateFormat.y(tkLocaleName),
        dayFormat: intl.DateFormat.d(tkLocaleName),
        weekdayFormat: intl.DateFormat.E(tkLocaleName),
        mediumDateFormat: intl.DateFormat.MMMEd(tkLocaleName),
        singleDigitHourFormat: intl.DateFormat('H', tkLocaleName),
        singleDigitMinuteFormat: intl.DateFormat.m(tkLocaleName),
        doubleDigitMinuteFormat: intl.DateFormat('mm', tkLocaleName),
        singleDigitSecondFormat: intl.DateFormat.s(tkLocaleName),
        decimalFormat: intl.NumberFormat.decimalPattern('en'),
      );

  @override
  String get alertDialogLabel => 'Duýduryş';
  @override
  String get anteMeridiemAbbreviation => 'go.öň';
  @override
  String get postMeridiemAbbreviation => 'go.soň';
  @override
  String get backButtonLabel => 'Yza';
  @override
  String get cancelButtonLabel => 'Ýatyr';
  @override
  String get clearButtonLabel => 'Arassala';
  @override
  String get copyButtonLabel => 'Göçür';
  @override
  String get cutButtonLabel => 'Kes';
  @override
  String get datePickerDateOrderString => 'dmy';
  @override
  String get datePickerDateTimeOrderString => 'date_time_dayPeriod';
  @override
  String get datePickerHourSemanticsLabelOther => r'sagat $hour';
  @override
  String? get datePickerHourSemanticsLabelOne => r'sagat $hour';
  @override
  String get datePickerMinuteSemanticsLabelOther => r'$minute minut';
  @override
  String? get datePickerMinuteSemanticsLabelOne => '1 minut';
  @override
  String get lookUpButtonLabel => 'Gözle';
  @override
  String get menuDismissLabel => 'Menýuny ýap';
  @override
  String get modalBarrierDismissLabel => 'Ýap';
  @override
  String get noSpellCheckReplacementsLabel => 'Çalşyk tapylmady';
  @override
  String get pasteButtonLabel => 'Goý';
  @override
  String get searchTextFieldPlaceholderLabel => 'Gözleg';
  @override
  String get searchWebButtonLabel => 'Internetde gözle';
  @override
  String get selectAllButtonLabel => 'Hemmesini saýla';
  @override
  String get shareButtonLabel => 'Paýlaş...';
  @override
  String get tabSemanticsLabelRaw => r'$tabCount bölümden $tabIndex';
  @override
  String get timerPickerHourLabelOther => 'sagat';
  @override
  String? get timerPickerHourLabelOne => 'sagat';
  @override
  String get timerPickerMinuteLabelOther => 'min.';
  @override
  String? get timerPickerMinuteLabelOne => 'min.';
  @override
  String get timerPickerSecondLabelOther => 'sek.';
  @override
  String? get timerPickerSecondLabelOne => 'sek.';
  @override
  String get todayLabel => 'Şu gün';

  static const LocalizationsDelegate<CupertinoLocalizations> delegate = _TkCupertinoDelegate();
}

class _TkCupertinoDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TkCupertinoDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == tkLocaleName;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    registerTurkmenDateSymbols();
    return SynchronousFuture<CupertinoLocalizations>(TkCupertinoLocalizations());
  }

  @override
  bool shouldReload(_TkCupertinoDelegate old) => false;
}
