// Turkmen date symbols for intl.
//
// intl ships date symbols for many languages, but not for Turkmen. They are registered the
// same way flutter_localizations registers its own (initializeDateFormattingCustom).

import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_symbols.dart';

/// The language code of Turkmen.
const tkLocaleName = 'tk';

bool _dateDataRegistered = false;

/// Registers Turkmen date symbols so `DateFormat(..., 'tk')` works.
void registerTurkmenDateSymbols() {
  if (_dateDataRegistered) return;
  initializeDateFormattingCustom(locale: tkLocaleName, symbols: _tkSymbols, patterns: _tkPatterns);
  _dateDataRegistered = true;
}

final _tkSymbols = DateSymbols(
  NAME: tkLocaleName,
  ERAS: const ['B.e.öň', 'B.e.'],
  ERANAMES: const ['biziň eramyzdan öň', 'biziň eramyz'],
  NARROWMONTHS: const ['Ý', 'F', 'M', 'A', 'M', 'I', 'I', 'A', 'S', 'O', 'N', 'D'],
  STANDALONENARROWMONTHS: const ['Ý', 'F', 'M', 'A', 'M', 'I', 'I', 'A', 'S', 'O', 'N', 'D'],
  MONTHS: const [
    'ýanwar',
    'fewral',
    'mart',
    'aprel',
    'maý',
    'iýun',
    'iýul',
    'awgust',
    'sentýabr',
    'oktýabr',
    'noýabr',
    'dekabr',
  ],
  STANDALONEMONTHS: const [
    'Ýanwar',
    'Fewral',
    'Mart',
    'Aprel',
    'Maý',
    'Iýun',
    'Iýul',
    'Awgust',
    'Sentýabr',
    'Oktýabr',
    'Noýabr',
    'Dekabr',
  ],
  SHORTMONTHS: const ['ýan', 'few', 'mart', 'apr', 'maý', 'iýun', 'iýul', 'awg', 'sen', 'okt', 'noý', 'dek'],
  STANDALONESHORTMONTHS: const ['Ýan', 'Few', 'Mart', 'Apr', 'Maý', 'Iýun', 'Iýul', 'Awg', 'Sen', 'Okt', 'Noý', 'Dek'],
  WEEKDAYS: const ['ýekşenbe', 'duşenbe', 'sişenbe', 'çarşenbe', 'penşenbe', 'anna', 'şenbe'],
  STANDALONEWEEKDAYS: const ['Ýekşenbe', 'Duşenbe', 'Sişenbe', 'Çarşenbe', 'Penşenbe', 'Anna', 'Şenbe'],
  SHORTWEEKDAYS: const ['ýb', 'db', 'sb', 'çb', 'pb', 'an', 'şb'],
  STANDALONESHORTWEEKDAYS: const ['Ýb', 'Db', 'Sb', 'Çb', 'Pb', 'An', 'Şb'],
  NARROWWEEKDAYS: const ['Ý', 'D', 'S', 'Ç', 'P', 'A', 'Ş'],
  STANDALONENARROWWEEKDAYS: const ['Ý', 'D', 'S', 'Ç', 'P', 'A', 'Ş'],
  SHORTQUARTERS: const ['1Ç', '2Ç', '3Ç', '4Ç'],
  QUARTERS: const ['1-nji çärýek', '2-nji çärýek', '3-nji çärýek', '4-nji çärýek'],
  AMPMS: const ['go.öň', 'go.soň'],
  DATEFORMATS: const ['d MMMM y EEEE', 'd MMMM y', 'd MMM y', 'dd.MM.y'],
  TIMEFORMATS: const ['HH:mm:ss zzzz', 'HH:mm:ss z', 'HH:mm:ss', 'HH:mm'],
  FIRSTDAYOFWEEK: 0,
  WEEKENDRANGE: const [5, 6],
  FIRSTWEEKCUTOFFDAY: 6,
  DATETIMEFORMATS: const ['{1} {0}', '{1} {0}', '{1} {0}', '{1} {0}'],
);

const _tkPatterns = <String, String>{
  'd': 'd',
  'E': 'ccc',
  'EEEE': 'cccc',
  'LLL': 'LLL',
  'LLLL': 'LLLL',
  'M': 'L',
  'Md': 'dd.MM',
  'MEd': 'dd.MM EEE',
  'MMM': 'LLL',
  'MMMd': 'd MMM',
  'MMMEd': 'd MMM EEE',
  'MMMM': 'LLLL',
  'MMMMd': 'd MMMM',
  'MMMMEEEEd': 'd MMMM EEEE',
  'QQQ': 'QQQ',
  'QQQQ': 'QQQQ',
  'y': 'y',
  'yM': 'MM.y',
  'yMd': 'dd.MM.y',
  'yMEd': 'dd.MM.y EEE',
  'yMMM': 'MMM y',
  'yMMMd': 'd MMM y',
  'yMMMEd': 'd MMM y EEE',
  'yMMMM': 'MMMM y',
  'yMMMMd': 'd MMMM y',
  'yMMMMEEEEd': 'd MMMM y EEEE',
  'yQQQ': 'y QQQ',
  'yQQQQ': 'y QQQQ',
  'H': 'HH',
  'Hm': 'HH:mm',
  'Hms': 'HH:mm:ss',
  'j': 'HH',
  'jm': 'HH:mm',
  'jms': 'HH:mm:ss',
  'jmv': 'HH:mm v',
  'jmz': 'HH:mm z',
  'jz': 'HH z',
  'm': 'm',
  'ms': 'mm:ss',
  's': 's',
  'v': 'v',
  'z': 'z',
  'zzzz': 'zzzz',
  'ZZZZ': 'ZZZZ',
};
