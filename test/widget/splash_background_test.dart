import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/features/authentication/presentation/widgets/splash_background.dart';

/// Always returns the same index, so the chosen photo is known.
class _FixedRandom implements Random {
  _FixedRandom(this.value);
  final int value;

  @override
  int nextInt(int max) => value % max;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

String _shownPhoto(WidgetTester tester) {
  final image = tester.widget<Image>(find.byType(Image)).image;
  final provider = image is ResizeImage ? image.imageProvider : image;
  return (provider as AssetImage).assetName;
}

void main() {
  testWidgets('shows the photo the random index picks', (tester) async {
    for (var i = 0; i < splashPhotos.length; i++) {
      await tester.pumpWidget(
        MaterialApp(
          home: SplashBackground(key: ValueKey(i), random: _FixedRandom(i)),
        ),
      );
      expect(_shownPhoto(tester), splashPhotos[i]);
    }
  });

  testWidgets('keeps the same photo when rebuilt', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SplashBackground(random: _FixedRandom(2))));
    await tester.pumpWidget(MaterialApp(home: SplashBackground(random: _FixedRandom(4))));
    expect(_shownPhoto(tester), splashPhotos[2]);
  });
}
