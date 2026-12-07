import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/vehicle_art.dart';

/// First screen for signed-out people: the city, a shared car, and one way in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.notice});
  static const path = '/welcome';
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        // Scrolls only when the screen is too short for everything (small phones, large text).
        body: CustomScrollView(slivers: [
          // Brand panel with the illustrated city.
          SliverToBoxAdapter(child: Container(
            decoration: const BoxDecoration(
              gradient: Brand.gradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              bottom: false,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceLg, Tokens.spaceXl, 0),
                  child: Row(children: [
                    const BrandMark(size: 38),
                    const SizedBox(width: Tokens.spaceSm),
                    Text.rich(
                      const TextSpan(children: [
                        TextSpan(text: 'Smart'),
                        TextSpan(text: 'Ride', style: TextStyle(color: Brand.mint)),
                      ]),
                      style: t.headlineMedium!.copyWith(color: Colors.white),
                    ),
                  ]),
                ),
                const SizedBox(height: Tokens.spaceLg),
                const CityScene(height: 250),
              ]),
            ),
          )),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(Tokens.spaceXl),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: Tokens.spaceSm),
                  Text('Your daily commute,\nshared.', style: t.displayLarge!.copyWith(height: 1.1)),
                  const SizedBox(height: Tokens.spaceMd),
                  for (final (icon, line) in const [
                    (Icons.edit_calendar_rounded, 'Set your commute once.'),
                    (Icons.nights_stay_rounded, 'Get matched with a driver every night.'),
                    (Icons.directions_car_rounded, 'Ride every morning, tracked live.'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(top: Tokens.spaceSm),
                      child: Row(children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: c.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(icon, size: 18, color: c.primary),
                        ),
                        const SizedBox(width: Tokens.spaceMd),
                        Expanded(child: Text(line, style: t.bodyMedium)),
                      ]),
                    ),
                  if (notice != null) ...[
                    const SizedBox(height: Tokens.spaceLg),
                    Text(notice!, style: t.bodyMedium!.copyWith(color: c.warningText)),
                  ],
                  const Spacer(),
                  AppButton(label: 'Continue with phone number', onPressed: () => context.push('/phone')),
                  const SizedBox(height: Tokens.spaceSm),
                  Center(child: Text('For students and office commuters in Lahore.', style: t.bodySmall)),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
