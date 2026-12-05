import 'package:flutter/material.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';

String legLabel(Leg leg) => leg == Leg.outbound ? 'Morning ride' : 'Return ride';

String vehicleLine(Vehicle v) => [v.colour, v.makeModel].whereType<String>().where((s) => s.isNotEmpty).join(' ');

/// What a rider sees once matched: driver first name, car, plate, own pickup time, co-rider count (Task-4.13).
class RiderTripCard extends StatelessWidget {
  const RiderTripCard({super.key, required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final me = trip.members.isEmpty ? null : trip.members.first;
    final others = trip.coRiderCount ?? 0;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(Icons.check_circle, color: c.successText, size: Tokens.sizeIcon),
            const SizedBox(width: Tokens.spaceSm),
            Expanded(child: Text('${legLabel(trip.leg)}: driver found', style: t.titleMedium)),
          ]),
          const SizedBox(height: Tokens.spaceMd),
          Row(children: [
            CircleAvatar(
              radius: Tokens.sizeAvatar / 2,
              backgroundColor: c.successSurface,
              child: Text(trip.driver.firstName.characters.first, style: t.titleMedium!.copyWith(color: c.successText)),
            ),
            const SizedBox(width: Tokens.spaceMd),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(trip.driver.firstName, style: t.titleMedium),
                Text(vehicleLine(trip.driver.vehicle), style: t.bodySmall),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd, vertical: Tokens.spaceXs),
              decoration: BoxDecoration(
                border: Border.all(color: c.border, width: Tokens.borderControl),
                borderRadius: BorderRadius.circular(Tokens.radiusInner),
              ),
              child: Text(trip.driver.vehicle.plate, style: t.labelLarge),
            ),
          ]),
          if (me != null) ...[
            const SizedBox(height: Tokens.spaceMd),
            Text('Pickup ${me.plannedPickupTime ?? ''} at ${me.pickup.label ?? 'your pickup point'}',
                style: t.bodyMedium),
          ],
          const SizedBox(height: Tokens.spaceXs),
          Text(others == 0 ? 'No other riders on this trip' : 'Sharing with $others other rider${others == 1 ? '' : 's'}',
              style: t.bodySmall),
        ],
      ),
    );
  }
}

/// What a driver sees: riders in pickup order with place and time (Task-4.13).
class DriverTripCard extends StatelessWidget {
  const DriverTripCard({super.key, required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final n = trip.members.length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(legLabel(trip.leg), style: t.titleMedium),
          Text('$n rider${n == 1 ? '' : 's'} · pick up in this order', style: t.bodySmall),
          const SizedBox(height: Tokens.spaceMd),
          for (final m in trip.members)
            Padding(
              padding: const EdgeInsets.only(bottom: Tokens.spaceMd),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(
                  radius: Tokens.sizeIcon * 0.6,
                  backgroundColor: c.primary,
                  child: Text('${m.order}', style: t.labelLarge!.copyWith(color: c.onPrimary)),
                ),
                const SizedBox(width: Tokens.spaceMd),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.firstName, style: t.titleMedium),
                    Text('${m.plannedPickupTime ?? ''} · ${m.pickup.label ?? 'Pickup'} → ${m.dropoff.label ?? 'Drop-off'}',
                        style: t.bodySmall),
                  ]),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}
