import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/config/server_address.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/legal_links.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../init/dependency_injection.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../profile/domain/profile.dart';
import '../bloc/settings_cubit.dart';
import '../widgets/language_switcher.dart';
import '../widgets/server_address_dialog.dart';

@RoutePage()
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _setLocale(BuildContext context, Locale locale) async {
    await context.read<SettingsCubit>().setLocale(locale);
    // The account remembers the language too, so SMS texts follow it. Best effort.
    try {
      await sl<ProfileRepository>().update(locale: locale.languageCode);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final current = context.watch<SettingsCubit>().state;
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: l.settingsLanguage,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: RadioGroup<String>(
              groupValue: current.languageCode,
              onChanged: (code) => code == null ? null : _setLocale(context, Locale(code)),
              child: Column(children: [
                for (final loc in supportedLocales)
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: loc.languageCode,
                    title: Text(languageName(l, loc.languageCode)),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          const _NewsSwitch(),
          if (ServerAddress.editable) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: Text(l.serverTitle),
                subtitle: Text(sl<ServerAddress>().current),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () async {
                  // The session belongs to the previous server, so a new address signs out.
                  if (await showServerAddressDialog(context) && context.mounted) {
                    context.read<AuthBloc>().add(const AuthLogoutRequested());
                  }
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          SectionCard(
            title: l.settingsAbout,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.settingsAboutText),
              const SizedBox(height: 8),
              const LegalLinks(),
            ]),
          ),
        ],
      ),
    );
  }
}

/// News and offers from the team. The choice is stored on the account, so it follows
/// the user to another phone. Booking and trip notifications are not affected.
class _NewsSwitch extends StatefulWidget {
  const _NewsSwitch();

  @override
  State<_NewsSwitch> createState() => _NewsSwitchState();
}

class _NewsSwitchState extends State<_NewsSwitch> {
  final _profiles = sl<ProfileRepository>();
  bool? _on;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _profiles.me().then((p) {
      if (mounted) setState(() => _on = p.newsPush);
    }, onError: (_) {});
  }

  Future<void> _set(bool on) async {
    final before = _on;
    setState(() {
      _on = on;
      _saving = true;
    });
    try {
      await _profiles.update(newsPush: on);
    } catch (e) {
      if (!mounted) return;
      setState(() => _on = before);
      showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.campaign_outlined),
        title: Text(l.settingsNews),
        subtitle: Text(l.settingsNewsHint),
        value: _on ?? true,
        onChanged: _on == null || _saving ? null : _set,
      ),
    );
  }
}
