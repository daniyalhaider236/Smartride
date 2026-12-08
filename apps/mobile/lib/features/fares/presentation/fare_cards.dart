import 'package:flutter/material.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../domain/fare_rules.dart';
import 'fare_sheet.dart';

/// Rider: an assigned ride whose fare is not agreed yet (FR09-01). Opens the bidding sheet.
class FarePromptCard extends StatelessWidget {
  const FarePromptCard({super.key, required this.ride});
  final RideInstance ride;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final when = '${ride.leg == Leg.outbound ? 'Pickup' : 'Return'} ${ride.pickupTime}';
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.payments_outlined),
          const SizedBox(width: Tokens.spaceSm),
          Expanded(child: Text('Agree your fare', style: t.titleMedium)),
        ]),
        const SizedBox(height: Tokens.spaceXs),
        Text('$when. See the fuel-based fair price, then make your offer to the driver.', style: t.bodySmall),
        const SizedBox(height: Tokens.spaceMd),
        AppButton(label: 'See fair price', onPressed: () => FareSheet.open(context, rideId: ride.id)),
      ]),
    );
  }
}

/// Driver: a rider's offer waiting for an answer (FR09-02): accept, counter or decline in the sheet.
class FareOfferCard extends StatelessWidget {
  const FareOfferCard({super.key, required this.fare});
  final FareSession fare;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final amount = acceptable(fare);
    final flagged = amount != null && isFlagged(amount, fare.marketFairPkr);
    final when = '${fare.leg == Leg.outbound ? 'Pickup' : 'Return'} ${fare.pickupTime}';
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(amount == null ? '${fare.with_}: fare not agreed yet' : '${fare.with_} offers PKR $amount',
            style: t.titleMedium),
        const SizedBox(height: Tokens.spaceXs),
        Text('$when · fair price PKR ${fare.marketFairPkr} (range ${fare.fairLowPkr}-${fare.fairHighPkr})'
            '${amount == null ? '' : ' · ${deviationLabel(amount, fare.marketFairPkr)}'}',
            style: t.bodySmall!.copyWith(color: flagged ? c.warningText : c.textMuted)),
        const SizedBox(height: Tokens.spaceMd),
        AppButton(
          label: amount == null ? 'Open' : 'Answer',
          variant: amount == null ? AppButtonVariant.secondary : AppButtonVariant.primary,
          onPressed: () => FareSheet.open(context, fareId: fare.id),
        ),
      ]),
    );
  }
}
