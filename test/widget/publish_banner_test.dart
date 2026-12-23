import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/features/home/presentation/widgets/publish_banner.dart';

import 'widgets_test.dart' show app;

void main() {
  for (final language in ['tk', 'ru', 'en']) {
    testWidgets('the banner fits a narrow phone with large text in $language', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      var taps = 0;
      await tester.pumpWidget(
        app(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
            child: PublishBanner(onPressed: () => taps++),
          ),
          locale: Locale(language),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.add_rounded));
      expect(taps, 1);
    });
  }
}
