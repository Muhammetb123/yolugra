import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_build.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/wire.dart';
import '../domain/app_update.dart';

UpdateInfo updateInfoFromJson(Map<String, dynamic> j) {
  final message = (j['message'] as String? ?? '').trim();
  return UpdateInfo(
    kind: fromWire(UpdateKind.values, j['update'], UpdateKind.none),
    latestBuild: j['latest_build'] as int? ?? 0,
    storeUrl: j['store_url'] as String? ?? '',
    message: message.isEmpty ? null : message,
  );
}

class AppUpdateRepositoryImpl implements AppUpdateRepository {
  AppUpdateRepositoryImpl(this._api, this._build);

  final ApiClient _api;
  final AppBuild _build;

  @override
  Future<UpdateInfo> check() async {
    if (!_build.known) return UpdateInfo.none;
    return updateInfoFromJson(
      await _api.get('/v1/app/version', query: {'platform': _build.platform, 'build': '${_build.build}'}),
    );
  }
}

/// Google Play's in-app updates on Android, the store page everywhere else. In-app
/// updates work only for installs from Google Play (closed testing included) and only
/// once Play offers this device a newer build; otherwise the store page opens.
class PlayStoreUpdater implements StoreUpdater {
  @override
  Future<bool> update({required bool immediate, required String storeUrl}) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final info = await InAppUpdate.checkForUpdate();
        if (info.updateAvailability == UpdateAvailability.updateAvailable ||
            info.updateAvailability == UpdateAvailability.developerTriggeredUpdateInProgress) {
          if (immediate && info.immediateUpdateAllowed) {
            return await InAppUpdate.performImmediateUpdate() == AppUpdateResult.success;
          }
          if (!immediate && info.flexibleUpdateAllowed) {
            if (await InAppUpdate.startFlexibleUpdate() != AppUpdateResult.success) return false;
            // The user already agreed; install the downloaded update (the app restarts).
            await InAppUpdate.completeFlexibleUpdate();
            return true;
          }
        }
      } catch (e) {
        // Sideloaded build, no Play services, or Play has not seen the update yet.
        debugPrint('In-app update unavailable: $e');
      }
    }
    final uri = Uri.tryParse(storeUrl);
    if (uri == null || !uri.hasScheme) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
