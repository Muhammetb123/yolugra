import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/profile.dart';

/// The profile's links: phone, vehicles, reviews, notifications, blocked users, settings.
class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final router = context.router;
    final items = [
      _MenuItem(
        Icons.phone_iphone_rounded,
        l.profilePhone,
        () => router.push(const ChangePhoneRoute()),
        subtitle: profile.phone == null ? null : Formatters.phone(profile.phone!),
      ),
      _MenuItem(Icons.directions_car_outlined, l.profileVehicles, () => router.push(const VehiclesRoute())),
      _MenuItem(
        Icons.star_outline_rounded,
        l.profileReviews,
        () => router.push(PublicProfileRoute(userId: profile.id)),
      ),
      _MenuItem(Icons.notifications_none_rounded, l.notificationsTitle, () => router.push(const NotificationsRoute())),
      _MenuItem(Icons.block_rounded, l.profileBlockedUsers, () => router.push(const BlockedUsersRoute())),
      _MenuItem(Icons.settings_outlined, l.profileSettings, () => router.push(const SettingsRoute())),
    ];
    return Card(
      child: Column(
        children: [
          for (final (i, item) in items.indexed) ...[if (i > 0) const Divider(indent: 56), item],
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem(this.icon, this.title, this.onTap, {this.subtitle});

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
