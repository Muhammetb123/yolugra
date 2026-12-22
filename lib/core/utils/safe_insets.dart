import 'package:flutter/widgets.dart';

/// [padding] plus the space the system navigation bar takes at the bottom, for scrollables that reach the
/// screen edge: the list still scrolls behind the bar, but its last button ends above it.
///
/// Adds nothing while the keyboard is open or under a bottom bar of the app, which already keep clear of it.
EdgeInsets withBottomInset(BuildContext context, EdgeInsets padding) =>
    padding.copyWith(bottom: padding.bottom + MediaQuery.paddingOf(context).bottom);
