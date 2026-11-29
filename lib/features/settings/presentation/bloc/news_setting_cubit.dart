import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../profile/domain/profile.dart';

class NewsSettingState extends Equatable {
  const NewsSettingState({this.on, this.saving = false, this.error});

  /// Null until the profile is loaded.
  final bool? on;
  final bool saving;

  /// The last failed change, for a message; the switch is back where it was.
  final Object? error;

  @override
  List<Object?> get props => [on, saving, error];
}

/// The user's choice to receive news from the team, stored on the account so it follows
/// them to another phone. Booking and trip notifications are not affected.
class NewsSettingCubit extends Cubit<NewsSettingState> {
  NewsSettingCubit(this._profiles) : super(const NewsSettingState());

  final ProfileRepository _profiles;

  Future<void> load() async {
    try {
      final p = await _profiles.me();
      if (!isClosed) emit(NewsSettingState(on: p.newsPush));
    } catch (_) {
      // The switch stays disabled; the next visit tries again.
    }
  }

  /// Shows [on] at once and saves it; a failure puts the switch back and reports.
  Future<void> set(bool on) async {
    final before = state.on;
    if (before == null || state.saving) return;
    emit(NewsSettingState(on: on, saving: true));
    try {
      await _profiles.update(newsPush: on);
      if (!isClosed) emit(NewsSettingState(on: on));
    } catch (e) {
      if (!isClosed) emit(NewsSettingState(on: before, error: e));
    }
  }
}
