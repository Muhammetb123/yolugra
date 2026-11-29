import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../bloc/app_update_cubit.dart';

/// Above the whole app: a full screen that cannot be passed while this build must
/// update, and a one-time prompt when an update is merely available. It checks at
/// start and whenever the app returns to the foreground.
class AppUpdateGate extends StatefulWidget {
  const AppUpdateGate({super.key, required this.navigatorKey, required this.child});

  /// The router's navigator, for the prompt dialog (this widget sits above it).
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends State<AppUpdateGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<AppUpdateCubit>().check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.read<AppUpdateCubit>().check();
  }

  Future<void> _offer(AppUpdateState s) async {
    final ctx = widget.navigatorKey.currentContext;
    if (ctx == null) return;
    final cubit = context.read<AppUpdateCubit>();
    final l = ctx.l10n;
    final update = await showDialog<bool>(
      context: ctx,
      builder: (dialog) => AlertDialog(
        icon: const Icon(Icons.system_update_rounded),
        title: Text(l.updateAvailableTitle),
        content: Text(s.info.message ?? l.updateAvailableText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l.updateLater)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l.updateNow)),
        ],
      ),
    );
    if (update == true) {
      if (!await cubit.update()) await cubit.postpone();
    } else {
      await cubit.postpone();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppUpdateCubit, AppUpdateState>(
      listenWhen: (a, b) => !a.offer && b.offer && !b.required,
      listener: (_, s) => _offer(s),
      buildWhen: (a, b) => a.required != b.required || a.updating != b.updating || a.info != b.info,
      builder: (context, s) => s.required
          ? Stack(
              children: [
                widget.child,
                Positioned.fill(child: _UpdateRequiredScreen(state: s)),
              ],
            )
          : widget.child,
    );
  }
}

class _UpdateRequiredScreen extends StatelessWidget {
  const _UpdateRequiredScreen({required this.state});

  final AppUpdateState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final cubit = context.read<AppUpdateCubit>();
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(Icons.system_update_rounded, size: 40, color: theme.colorScheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: 24),
                    Text(l.updateRequiredTitle, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    Text(
                      state.info.message ?? l.updateRequiredText,
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: state.updating ? null : cubit.update,
                        icon: state.updating
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.download_rounded),
                        label: Text(l.updateNow),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: state.updating ? null : () => cubit.check(force: true),
                      child: Text(l.updateRetry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
