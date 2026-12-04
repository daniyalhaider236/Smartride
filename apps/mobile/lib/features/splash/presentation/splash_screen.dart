import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';

/// First screen while the session is restored (wired in Task-4.3).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const path = '/';

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('SmartRide', style: t.displayLarge!.copyWith(color: c.primary)),
              const SizedBox(height: Tokens.spaceSm),
              Text('Your weekly commute, settled the night before', style: t.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: Tokens.spaceXxxl),
              const SizedBox.square(dimension: Tokens.sizeIcon, child: CircularProgressIndicator(strokeWidth: Tokens.borderFocus)),
            ],
          ),
        ),
      ),
    );
  }
}
