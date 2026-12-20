import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../widgets/app_navigation_bar.dart';

/// Bottom navigation: Home, Search, Publish, My trips, Profile.
@RoutePage()
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  /// The publish tab, drawn as the bar's main action.
  static const _publishIndex = 2;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AutoTabsRouter(
      routes: const [HomeRoute(), SearchRoute(), PublishTripRoute(), MyTripsRoute(), ProfileRoute()],
      builder: (context, child) {
        final tabs = AutoTabsRouter.of(context);
        return Scaffold(
          body: child,
          bottomNavigationBar: AppNavigationBar(
            selectedIndex: tabs.activeIndex,
            onSelected: tabs.setActiveIndex,
            actionIndex: _publishIndex,
            items: [
              AppNavigationItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: l.navHome),
              AppNavigationItem(icon: Icons.search_rounded, selectedIcon: Icons.search_rounded, label: l.navSearch),
              AppNavigationItem(icon: Icons.add_rounded, selectedIcon: Icons.add_rounded, label: l.navPublish),
              AppNavigationItem(
                icon: Icons.directions_car_outlined,
                selectedIcon: Icons.directions_car_rounded,
                label: l.navMyTrips,
              ),
              AppNavigationItem(
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: l.navProfile,
              ),
            ],
          ),
        );
      },
    );
  }
}
