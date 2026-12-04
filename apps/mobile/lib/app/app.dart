import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

/// Root widget. Riders get the light theme; driver mode switches to night (Task-4.10).
class SmartRideApp extends ConsumerWidget {
  const SmartRideApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'SmartRide',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.rider(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
