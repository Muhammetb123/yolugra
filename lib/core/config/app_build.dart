import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Which app build this is, as the store knows it. The backend decides from it whether
/// the build must or may update (`/v1/app/version`, and 426 on every request from a
/// build below the minimum).
class AppBuild {
  const AppBuild({required this.platform, required this.build, this.version = ''});

  /// Neither Android nor iOS (web, desktop, tests): no update policy applies.
  static const none = AppBuild(platform: '', build: 0);

  /// `android` or `ios`; empty elsewhere.
  final String platform;

  /// The build number: Android versionCode, the number after "+" in pubspec.yaml.
  final int build;

  /// The version name, for display (for example 0.0.1).
  final String version;

  bool get known => platform.isNotEmpty && build > 0;

  /// Headers the backend reads on every request.
  Map<String, String> get headers => known ? {'X-App-Platform': platform, 'X-App-Build': '$build'} : const {};

  /// Reads the installed build. Falls back to [none] where it cannot be read.
  static Future<AppBuild> load() async {
    if (kIsWeb) return none;
    final platform = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => '',
    };
    if (platform.isEmpty) return none;
    try {
      final info = await PackageInfo.fromPlatform();
      return AppBuild(platform: platform, build: int.tryParse(info.buildNumber) ?? 0, version: info.version);
    } catch (e) {
      debugPrint('Build number unavailable: $e');
      return none;
    }
  }
}
