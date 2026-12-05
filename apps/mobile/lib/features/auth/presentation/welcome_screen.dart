import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.notice});
  static const path = '/welcome';
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.spaceXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Text('SmartRide', style: t.displayLarge!.copyWith(color: c.primary)),
              const SizedBox(height: Tokens.spaceMd),
              Text('Set your commute once.\nGet matched every night.\nRide every morning.', style: t.titleMedium),
              const SizedBox(height: Tokens.spaceLg),
              Text('For students and office commuters in Lahore.', style: t.bodySmall),
              if (notice != null) ...[
                const SizedBox(height: Tokens.spaceLg),
                Text(notice!, style: t.bodyMedium!.copyWith(color: c.warningText)),
              ],
              const Spacer(),
              AppButton(label: 'Continue with phone number', onPressed: () => context.push('/phone')),
            ],
          ),
        ),
      ),
    );
  }
}
