import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/vehicle_art.dart';
import '../../commute/data/commute_repository.dart';
import '../../commute/presentation/rider_home_tab.dart' show ErrorCard;
import '../../fares/presentation/fare_cards.dart';
import '../../ratings/data/rating_repository.dart';
import '../../ratings/presentation/rating_cards.dart';
import '../../trips/data/trip_repository.dart';
import '../../trips/presentation/trip_cards.dart';
import 'coming_check_card.dart';
import 'day_choice_card.dart';

/// The coming week's rides with the travel-or-skip choice (Task-4.12).
class RidesTab extends ConsumerWidget {
  const RidesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final rides = ref.watch(ridesProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(ridesProvider);
        ref.invalidate(pendingRatingsProvider);
        await ref.read(ridesProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceSm, Tokens.spaceXl, Tokens.spaceXxl),
        children: [
          const HeroBanner(
            eyebrow: 'THIS WEEK',
            title: 'Rides',
            subtitle: 'Travel or skip each day. No answer by 10 PM means you are going.',
            height: 168,
            passengers: 1,
          ),
          const SizedBox(height: Tokens.spaceXxl),
          const PendingRatingsSection(), // FR14-01: rate last week's completed rides
          ...rides.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) =>
                [ErrorCard(message: ApiFailure.from(e).message, onRetry: () => ref.invalidate(ridesProvider))],
            data: (list) => list.isEmpty
                ? [AppCard(child: Text('No rides this week. Set up your commute on Home (open the menu at the top right).',
                    style: t.bodyMedium))]
                : [
                    // An open "are you coming?" check comes first (Task-5.7).
                    for (final r in list.where((r) => r.comingCheck == true)) ...[
                      ComingCheckCard(ride: r),
                      const SizedBox(height: Tokens.spaceLg),
                    ],
                    // Assigned rides whose fare is not agreed yet (Task-2.6, FR09).
                    for (final r in list.where((r) => r.status == RideStatus.assigned && r.fareAgreedPkr == null)) ...[
                      FarePromptCard(ride: r),
                      const SizedBox(height: Tokens.spaceLg),
                    ],
                    for (final e in ridesByDay(list).entries) ...[
                      DayChoiceCard(day: e.key, rides: e.value),
                      const SizedBox(height: Tokens.spaceLg),
                      for (final trip in tripsOn(ref, e.key)) ...[
                        RiderTripCard(trip: trip),
                        const SizedBox(height: Tokens.spaceLg),
                      ],
                    ],
                  ],
          ),
        ],
      ),
    );
  }
}

/// Home-tab card for the next day that still has a choice to make, if any.
class NextChoiceCard extends ConsumerWidget {
  const NextChoiceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rides = ref.watch(ridesProvider).valueOrNull;
    if (rides == null || rides.isEmpty) return const SizedBox.shrink();
    final days = ridesByDay(rides);
    final now = DateTime.now();
    // The earliest day still open for a choice; otherwise the earliest day (today, locked).
    final open = days.entries.where((e) => now.isBefore(e.value.first.confirmDeadline.toLocal()));
    final pick = open.isNotEmpty ? open.first : days.entries.first;
    return Padding(
      padding: const EdgeInsets.only(top: Tokens.spaceLg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DayChoiceCard(day: pick.key, rides: pick.value),
        for (final trip in tripsOn(ref, pick.key)) ...[
          const SizedBox(height: Tokens.spaceLg),
          RiderTripCard(trip: trip),
        ],
      ]),
    );
  }
}

/// The rider's matched trips on [day], morning first (empty while loading or on error).
List<Trip> tripsOn(WidgetRef ref, DateTime day) {
  final all = ref.watch(upcomingTripsProvider).valueOrNull ?? const <Trip>[];
  return all.where((t) => dateOf(t.serviceDate) == day).toList()
    ..sort((a, b) => a.leg.name.compareTo(b.leg.name)); // 'outbound' before 'return'
}
