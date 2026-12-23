import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the Roboto that ships with the Flutter SDK. Tests that measure text need it: the default test font
/// draws every letter as a wide square.
Future<void> loadRoboto() async {
  final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['regular', 'medium', 'bold', 'black']) {
    final bytes = File('$fonts/roboto-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
