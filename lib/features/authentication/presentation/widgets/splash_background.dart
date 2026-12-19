import 'dart:math';

import 'package:flutter/material.dart';

/// Road photos for the splash screen; one is picked at random on every launch.
const splashPhotos = [
  'assets/images/splash/road_1.jpg',
  'assets/images/splash/road_2.jpg',
  'assets/images/splash/road_3.jpg',
  'assets/images/splash/road_4.jpg',
  'assets/images/splash/road_5.jpg',
];

/// A full-screen road photo, darkened at the top and bottom so white text stays readable on any of them.
class SplashBackground extends StatefulWidget {
  const SplashBackground({super.key, this.random});

  /// Chooses the photo; tests pass a seeded one.
  final Random? random;

  @override
  State<SplashBackground> createState() => _SplashBackgroundState();
}

class _SplashBackgroundState extends State<SplashBackground> {
  static const _shade = Color(0xB3000000);

  // Picked once per state, so a rebuild (an auth state change) does not swap the photo.
  late final String _photo = splashPhotos[(widget.random ?? Random()).nextInt(splashPhotos.length)];

  @override
  Widget build(BuildContext context) {
    // Decoding at screen width keeps a 1080 px photo from costing more memory than the screen shows.
    final cacheWidth = (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round();
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(_photo, fit: BoxFit.cover, cacheWidth: cacheWidth, gaplessPlayback: true),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_shade, Colors.transparent, Colors.transparent, _shade],
              stops: [0, 0.5, 0.6, 1],
            ),
          ),
        ),
      ],
    );
  }
}
