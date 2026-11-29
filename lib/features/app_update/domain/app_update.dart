import 'package:equatable/equatable.dart';

/// What this build should do, as the backend decides it.
enum UpdateKind { none, optional, required }

/// The answer of `/v1/app/version` for this build.
class UpdateInfo extends Equatable {
  const UpdateInfo({this.kind = UpdateKind.none, this.latestBuild = 0, this.storeUrl = '', this.message});

  static const none = UpdateInfo();

  final UpdateKind kind;

  /// The newest build in the store; an optional prompt postponed for it is not repeated.
  final int latestBuild;

  /// Opens the store when the in-app update flow is unavailable.
  final String storeUrl;

  /// Staff text in the app language; null shows the app's own.
  final String? message;

  UpdateInfo copyWith({UpdateKind? kind}) =>
      UpdateInfo(kind: kind ?? this.kind, latestBuild: latestBuild, storeUrl: storeUrl, message: message);

  @override
  List<Object?> get props => [kind, latestBuild, storeUrl, message];
}

abstract interface class AppUpdateRepository {
  /// Asks the backend what this build should do. [UpdateInfo.none] where the build is
  /// unknown (web, desktop).
  Future<UpdateInfo> check();
}

/// Starts the platform's update flow.
abstract interface class StoreUpdater {
  /// Updates through Google Play inside the app where possible, otherwise opens
  /// [storeUrl]. [immediate] runs the blocking full-screen flow; otherwise the update
  /// downloads in the background and installs when ready. False when the user declined
  /// or nothing could be opened.
  Future<bool> update({required bool immediate, required String storeUrl});
}
