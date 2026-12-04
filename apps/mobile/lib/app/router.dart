import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/splash/presentation/splash_screen.dart';

/// App routes. Feature routes are added by later tasks.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: SplashScreen.path,
    routes: [
      GoRoute(path: SplashScreen.path, builder: (context, state) => const SplashScreen()),
    ],
  );
});
