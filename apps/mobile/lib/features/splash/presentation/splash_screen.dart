import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/application/session_controller.dart';

/// Shown while the saved session is checked; offers retry when the server is unreachable.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  static const path = '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(sessionProvider);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.spaceXl),
          child: Column(
            children: [
              const Spacer(),
              Text('SmartRide', style: t.displayLarge!.copyWith(color: c.primary)),
              const SizedBox(height: Tokens.spaceSm),
              Text('Your weekly commute, settled the night before', style: t.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: Tokens.spaceXxxl),
              if (s is SessionUnreachable) ...[
                Text(s.failure.message, style: t.bodyMedium, textAlign: TextAlign.center),
                const Spacer(),
                AppButton(label: 'Try again', onPressed: () => ref.read(sessionProvider.notifier).restore()),
              ] else ...[
                const SizedBox.square(
                    dimension: Tokens.sizeIcon, child: CircularProgressIndicator(strokeWidth: Tokens.borderFocus)),
                const Spacer(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
