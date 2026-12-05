import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';
import '../../commute/presentation/rider_home_tab.dart' show ErrorCard;
import '../../rides/presentation/day_choice_card.dart' show dateOf, dayName;
import '../data/trip_repository.dart';
import 'trip_cards.dart';

/// Driver's upcoming trips, grouped by day (Task-4.13).
class DriverTripsTab extends ConsumerWidget {
  const DriverTripsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final trips = ref.watch(upcomingTripsProvider);
    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(upcomingTripsProvider);
        await ref.read(upcomingTripsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.all(Tokens.spaceXl),
        children: [
          Text('Trips', style: t.headlineMedium),
          const SizedBox(height: Tokens.spaceXxl),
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
