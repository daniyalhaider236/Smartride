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

/// Session-driven routing: the session decides where a person may be.
String? sessionRedirect(SessionState s, String location) {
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

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: SplashScreen.path,
    refreshListenable: SessionListenable(ref),
    redirect: (context, state) => sessionRedirect(ref.read(sessionProvider), state.matchedLocation),
    routes: [
      GoRoute(path: SplashScreen.path, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: WelcomeScreen.path,
        builder: (_, _) {
          final s = ref.read(sessionProvider);
          return WelcomeScreen(notice: s is SignedOut ? s.notice : null);
        },
      ),
      GoRoute(path: PhoneScreen.path, builder: (_, _) => const PhoneScreen()),
      GoRoute(path: OtpScreen.path, builder: (_, state) => OtpScreen(args: state.extra! as OtpArgs)),
      GoRoute(path: SetupScreen.path, builder: (_, _) => const SetupScreen()),
      GoRoute(path: VehicleScreen.path, builder: (_, _) => const VehicleScreen()),
      for (final p in ['/rider', '/driver'])
        GoRoute(
          path: p,
          builder: (_, _) => HomeShell(user: (ref.read(sessionProvider) as SignedIn).user),
        ),
    ],
  );
});
