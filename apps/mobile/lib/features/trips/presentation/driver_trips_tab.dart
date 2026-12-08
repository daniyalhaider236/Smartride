import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/vehicle_art.dart';
import '../../commute/presentation/rider_home_tab.dart' show ErrorCard;
import '../../fares/data/fare_repository.dart';
import '../../fares/presentation/fare_cards.dart';
import '../../ratings/data/rating_repository.dart';
import '../../ratings/presentation/rating_cards.dart';
import '../../rides/presentation/day_choice_card.dart' show dateOf, dayName;
import '../data/trip_repository.dart';
import 'reassignment_cards.dart';
import 'trip_cards.dart';

/// Driver's upcoming trips, grouped by day (Task-4.13).
class DriverTripsTab extends ConsumerWidget {
  const DriverTripsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final trips = ref.watch(upcomingTripsProvider);
    final offers = ref.watch(reassignmentOffersProvider).value ?? const [];
    final fares = ref.watch(openFaresProvider).value ?? const [];
    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(upcomingTripsProvider);
        ref.invalidate(reassignmentOffersProvider);
        ref.invalidate(openFaresProvider);
        ref.invalidate(pendingRatingsProvider);
        await ref.read(upcomingTripsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceSm, Tokens.spaceXl, Tokens.spaceXxl),
        children: [
          const HeroBanner(
            eyebrow: 'COMING UP',
            title: 'Trips',
            subtitle: 'Your riders, in pickup order. Matching runs every night at 10:15 PM.',
            height: 168,
            passengers: 3,
          ),
          const SizedBox(height: Tokens.spaceXxl),
          for (final offer in offers) ...[
            BackupOfferCard(offer: offer),
            const SizedBox(height: Tokens.spaceLg),
          ],
          const PendingRatingsSection(), // FR14-01: rate riders from completed trips
          // Riders' fare offers waiting for an answer (Task-2.6, FR09-02).
          for (final fare in fares) ...[
            FareOfferCard(fare: fare),
            const SizedBox(height: Tokens.spaceLg),
          ],
          ...trips.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) =>
                [ErrorCard(message: ApiFailure.from(e).message, onRetry: () => ref.invalidate(upcomingTripsProvider))],
            data: (list) => list.isEmpty
                ? [AppCard(child: Text('No riders yet. Matching runs every night at 10:15 PM.', style: t.bodyMedium))]
                : [
                    for (final trip in list) ...[
                      Text(dayName(dateOf(trip.serviceDate), now), style: t.bodySmall),
                      const SizedBox(height: Tokens.spaceSm),
                      if (trip.routeCheck ?? false) ...[
                        RouteCheckCard(trip: trip),
                        const SizedBox(height: Tokens.spaceSm),
                      ],
                      DriverTripCard(trip: trip),
                      const SizedBox(height: Tokens.spaceLg),
                    ],
                  ],
          ),
        ],
      ),
    );
  }
}
