// Basic widget strings in Turkmen.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'tk_date_symbols.dart';

/// Basic widget strings (text selection, reordering) in Turkmen.
class TkWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const TkWidgetsLocalizations();

  @override
  String get copyButtonLabel => 'Göçür';
  @override
  String get cutButtonLabel => 'Kes';
  @override
  String get lookUpButtonLabel => 'Gözle';
  @override
  String get pasteButtonLabel => 'Goý';
  @override
  String get searchWebButtonLabel => 'Internetde gözle';
  @override
  String get selectAllButtonLabel => 'Hemmesini saýla';
  @override
  String get shareButtonLabel => 'Paýlaş';
  @override
  String get reorderItemDown => 'Aşak süýşür';
  @override
  String get reorderItemLeft => 'Çepe süýşür';
  @override
  String get reorderItemRight => 'Saga süýşür';
  @override
  String get reorderItemToEnd => 'Ahyryna süýşür';
  @override
  String get reorderItemToStart => 'Başyna süýşür';
  @override
  String get reorderItemUp => 'Ýokary süýşür';

  static const LocalizationsDelegate<WidgetsLocalizations> delegate = _TkWidgetsDelegate();
}

class _TkWidgetsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const _TkWidgetsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == tkLocaleName;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(const TkWidgetsLocalizations());

  @override
  bool shouldReload(_TkWidgetsDelegate old) => false;
}
