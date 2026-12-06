import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartride_api/smartride_api.dart';

import '../features/auth/application/session_controller.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/auth/presentation/phone_screen.dart';
import '../features/auth/presentation/setup_screen.dart';
import '../features/auth/presentation/vehicle_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/shell/presentation/home_shell.dart';
import '../features/splash/presentation/splash_screen.dart';

const _signedOutPaths = {WelcomeScreen.path, PhoneScreen.path, OtpScreen.path};

/// Session-driven routing: the session decides where a person may be. Until the two-second opening screen has
/// finished ([introDone]) everyone stays on it.
String? sessionRedirect(SessionState s, String location, {bool introDone = true}) {
  if (!introDone) return location == SplashScreen.path ? null : SplashScreen.path;
  switch (s) {
    case SessionLoading() || SessionUnreachable():
      return location == SplashScreen.path ? null : SplashScreen.path;
    case SignedOut():
      return _signedOutPaths.contains(location) ? null : WelcomeScreen.path;
    case SignedIn(:final user):
      if (user.isNew) {
        return location == SetupScreen.path || location == VehicleScreen.path ? null : SetupScreen.path;
      }
      final home = user.activeRole == Role.driver ? '/driver' : '/rider';
      if (location == VehicleScreen.path) return null;
      return location == home ? null : home;
  }
}

/// Re-runs the redirect when the session changes or the opening screen finishes.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(sessionProvider, (_, _) => notifyListeners());
    ref.listen(introDoneProvider, (_, _) => notifyListeners());
  }
}

/// Screens fade in, so leaving the opening screen is a calm cross-fade rather than a slide.
Page<void> _fade(GoRouterState state, Widget child) => CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 450),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut), child: child),
    );

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: SplashScreen.path,
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) => sessionRedirect(ref.read(sessionProvider), state.matchedLocation,
        introDone: ref.read(introDoneProvider)),
    routes: [
      GoRoute(path: SplashScreen.path, pageBuilder: (_, st) => _fade(st, const SplashScreen())),
      GoRoute(
        path: WelcomeScreen.path,
        pageBuilder: (_, st) {
          final s = ref.read(sessionProvider);
          return _fade(st, WelcomeScreen(notice: s is SignedOut ? s.notice : null));
        },
      ),
      GoRoute(path: PhoneScreen.path, builder: (_, _) => const PhoneScreen()),
      GoRoute(path: OtpScreen.path, builder: (_, state) => OtpScreen(args: state.extra! as OtpArgs)),
      GoRoute(path: SetupScreen.path, pageBuilder: (_, st) => _fade(st, const SetupScreen())),
      GoRoute(path: VehicleScreen.path, builder: (_, _) => const VehicleScreen()),
      for (final p in ['/rider', '/driver'])
        GoRoute(
          path: p,
          pageBuilder: (_, st) => _fade(st, HomeShell(user: (ref.read(sessionProvider) as SignedIn).user)),
        ),
    ],
  );
});
