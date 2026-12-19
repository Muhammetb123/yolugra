import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/errors/error_text.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/splash_background.dart';

/// Keeps white text readable where a photo has a bright sky.
const _textShadow = [Shadow(color: Color(0x80000000), blurRadius: 8)];

/// Shown while the stored session is checked. Navigation away is driven by AuthBloc.
@RoutePage()
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // When the session was resolved before this page appeared, route from here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = context.router;
      switch (context.read<AuthBloc>().state) {
        case AuthAuthenticated(needsProfile: true):
          router.replaceAll([const CompleteProfileRoute()]);
        case AuthAuthenticated():
          router.replaceAll([const MainShellRoute()]);
        case AuthUnauthenticated():
          router.replaceAll([const PhoneRoute()]);
        default:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const SplashBackground(),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 72, 32, 40),
                child: Column(
                  children: [
                    const AppLogo(size: 96),
                    const SizedBox(height: 20),
                    Text(
                      l.appName,
                      style: text.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        shadows: _textShadow,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.appTagline,
                      style: text.titleMedium?.copyWith(color: Colors.white, shadows: _textShadow),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    const _SplashStatus(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A spinner while the session is checked, or the error with a retry button.
class _SplashStatus extends StatelessWidget {
  const _SplashStatus();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthRestoreFailed) return const CircularProgressIndicator(color: Colors.white);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorText(l, state.error),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => context.read<AuthBloc>().add(const AuthStarted()),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.commonRetry),
            ),
          ],
        );
      },
    );
  }
}
