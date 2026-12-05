import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';
import '../../commute/data/commute_repository.dart';
import '../../commute/presentation/rider_home_tab.dart' show ErrorCard;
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
        await ref.read(ridesProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.all(Tokens.spaceXl),
        children: [
          Text('Rides', style: t.headlineMedium),
          const SizedBox(height: Tokens.spaceXxl),
          ...rides.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) =>
                [ErrorCard(message: ApiFailure.from(e).message, onRetry: () => ref.invalidate(ridesProvider))],
            data: (list) => list.isEmpty
                ? [AppCard(child: Text('No rides this week. Set up your commute on the Home tab.',
                    style: t.bodyMedium))]
                : [
                    for (final e in ridesByDay(list).entries) ...[
                      DayChoiceCard(day: e.key, rides: e.value),
                      const SizedBox(height: Tokens.spaceLg),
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
      child: DayChoiceCard(day: pick.key, rides: pick.value),
    );
  }
}
