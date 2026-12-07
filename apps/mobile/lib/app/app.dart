import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/appearance.dart';
import 'router.dart';

/// Root widget. Light or dark comes from Settings, the same for riders and drivers (FDR-0003 proposal).
class SmartRideApp extends ConsumerWidget {
  const SmartRideApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'SmartRide',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(appearanceProvider).mode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
