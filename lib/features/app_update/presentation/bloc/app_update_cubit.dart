import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/app_update.dart';

class AppUpdateState extends Equatable {
  const AppUpdateState({this.info = UpdateInfo.none, this.offer = false, this.updating = false});

  final UpdateInfo info;

  /// Show the optional update prompt now: an update is available and the user has not
  /// postponed this build recently.
  final bool offer;

  /// The store's update flow is running.
  final bool updating;

  bool get required => info.kind == UpdateKind.required;

  @override
  List<Object?> get props => [info, offer, updating];
}

/// Whether this build must or may update. It asks the backend at start and when the
/// app returns to the foreground (at most every [interval], always while an update is
/// required), and switches to "required" at once when the API refuses the build (426).
/// A failed check changes nothing: the app never blocks itself for being offline.
class AppUpdateCubit extends Cubit<AppUpdateState> {
  AppUpdateCubit(
    this._repo,
    this._updater,
    this._prefs, {
    Stream<void>? refused,
    this.interval = const Duration(hours: 6),
    this.postponeFor = const Duration(days: 3),
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        super(const AppUpdateState()) {
    _refused = refused?.listen((_) => _onRefused());
  }

  final AppUpdateRepository _repo;
  final StoreUpdater _updater;
  final SharedPreferences _prefs;
  final Duration interval;

  /// How long "Later" silences the prompt for the same build.
  final Duration postponeFor;
  final DateTime Function() _now;
  StreamSubscription<void>? _refused;
  DateTime? _checkedAt;
  Future<void>? _checking;

  static const _postponedBuildKey = 'update_postponed_build';
  static const _postponedAtKey = 'update_postponed_at';

  /// Asks the backend unless it was asked within [interval]. [force] always asks.
  Future<void> check({bool force = false}) {
    final last = _checkedAt;
    if (!force && !state.required && last != null && _now().difference(last) < interval) return Future.value();
    return _checking ??= _check().whenComplete(() => _checking = null);
  }

  Future<void> _check() async {
    try {
      final info = await _repo.check();
      _checkedAt = _now();
      if (!isClosed) emit(AppUpdateState(info: info, offer: info.kind == UpdateKind.optional && !_postponed(info)));
    } catch (_) {
      // Offline or a server error: keep what is known and try again later.
    }
  }

  void _onRefused() {
    if (isClosed || state.required) return;
    emit(AppUpdateState(info: state.info.copyWith(kind: UpdateKind.required)));
    // For the store link and the staff text.
    unawaited(check(force: true));
  }

  bool _postponed(UpdateInfo info) {
    final build = _prefs.getInt(_postponedBuildKey);
    final at = _prefs.getInt(_postponedAtKey);
    if (build == null || at == null || build < info.latestBuild) return false;
    return _now().difference(DateTime.fromMillisecondsSinceEpoch(at)) < postponeFor;
  }

  /// "Later" on the optional prompt: silent for this build for [postponeFor].
  Future<void> postpone() async {
    emit(AppUpdateState(info: state.info));
    await _prefs.setInt(_postponedBuildKey, state.info.latestBuild);
    await _prefs.setInt(_postponedAtKey, _now().millisecondsSinceEpoch);
  }

  /// Starts the update. False when it could not start or the user declined it.
  Future<bool> update() async {
    if (state.updating) return false;
    emit(AppUpdateState(info: state.info, updating: true));
    try {
      return await _updater.update(immediate: state.required, storeUrl: state.info.storeUrl);
    } catch (_) {
      return false;
    } finally {
      if (!isClosed) emit(AppUpdateState(info: state.info));
    }
  }

  @override
  Future<void> close() async {
    await _refused?.cancel();
    return super.close();
  }
}
