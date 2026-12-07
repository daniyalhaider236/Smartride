import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/appearance.dart';
import '../features/auth/application/session_controller.dart';
import '../features/notifications/push_registration.dart';
import '../features/safety/data/emergency_contacts_repository.dart';
import 'router.dart';

/// Root widget. Light or dark comes from Settings, the same for riders and drivers (FDR-0003 proposal).
/// After sign-in the phone registers for notifications (Task-3.8).
class SmartRideApp extends ConsumerWidget {
  const SmartRideApp({super.key, this.registerForPush = true});

  /// Tests turn this off: there is no Firebase in a widget test.
  final bool registerForPush;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (registerForPush) {
      ref.listen(sessionProvider, (before, now) {
        if (now is SignedIn && before is! SignedIn) {
          ref.read(pushRegistrationProvider).start();
          // Keep the emergency contacts cached on the phone, so an SOS can text them even offline (Task-3.5).
          ref.read(emergencyContactsRepositoryProvider).load();
        }
        if (now is SignedOut && before is SignedIn) ref.read(pushRegistrationProvider).stop();
      });
    }
    return MaterialApp.router(
      title: 'SmartRide',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(appearanceProvider).mode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
