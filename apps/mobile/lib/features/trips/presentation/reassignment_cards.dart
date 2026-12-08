import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../data/trip_repository.dart';

/// Earliest planned pickup on the trip, as HH:MM.
String? firstPickup(Trip trip) {
  final times = [for (final m in trip.members) if (m.plannedPickupTime != null) m.plannedPickupTime!]..sort();
  return times.isEmpty ? null : times.first;
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.title, required this.body, required this.actions});
  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Tokens.spaceLg),
      decoration: BoxDecoration(
        color: c.warningSurface,
        borderRadius: BorderRadius.circular(Tokens.radiusCard),
        border: Border.all(color: c.warningText.withValues(alpha: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(icon, color: c.warningText),
          const SizedBox(width: Tokens.spaceSm),
          Expanded(child: Text(title, style: t.titleMedium!.copyWith(color: c.warningText))),
        ]),
        const SizedBox(height: Tokens.spaceXs),
        Text(body, style: t.bodySmall),
        const SizedBox(height: Tokens.spaceMd),
        ...actions,
      ]),
    );
  }
}

/// SmartRide asked the driver "on your way?" because the route was not started 45 minutes before pickup
/// (Task-5.8, FR08-01). Answering keeps the trip; silence hands it to a backup driver at 30 minutes.
class RouteCheckCard extends ConsumerStatefulWidget {
  const RouteCheckCard({super.key, required this.trip});
  final Trip trip;

  @override
  ConsumerState<RouteCheckCard> createState() => _RouteCheckCardState();
}

class _RouteCheckCardState extends ConsumerState<RouteCheckCard> {
  bool _busy = false;

  Future<void> _go() async {
    setState(() => _busy = true);
    try {
      await ref.read(tripRepositoryProvider).onMyWay(widget.trip.id);
      ref.invalidate(upcomingTripsProvider);
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final at = firstPickup(widget.trip);
    return _Banner(
      icon: Icons.timer_outlined,
      title: at == null ? 'Are you on your way?' : 'Pickup at $at: are you on your way?',
      body: 'Your riders are waiting. If you do not confirm, this trip goes to a backup driver.',
      actions: [
        AppButton(label: "I'm on my way", icon: Icons.check_rounded, loading: _busy, onPressed: _busy ? null : _go),
      ],
    );
  }
}

/// A backup or surge request: another driver has not started their route (Task-5.8, FR08-02/03).
/// First driver to accept takes the trip.
class BackupOfferCard extends ConsumerStatefulWidget {
  const BackupOfferCard({super.key, required this.offer});
  final ReassignmentOffer offer;

  @override
  ConsumerState<BackupOfferCard> createState() => _BackupOfferCardState();
}

class _BackupOfferCardState extends ConsumerState<BackupOfferCard> {
  String? _busy;

  Future<void> _answer(bool accept) async {
    setState(() => _busy = accept ? 'accept' : 'decline');
    final repo = ref.read(tripRepositoryProvider);
    try {
      if (accept) {
        await repo.acceptOffer(widget.offer.id);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('The trip is yours. Your riders have been told.')));
        }
      } else {
        await repo.declineOffer(widget.offer.id);
      }
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      ref.invalidate(reassignmentOffersProvider);
      ref.invalidate(upcomingTripsProvider);
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.offer;
    final riders = '${o.riders} rider${o.riders == 1 ? '' : 's'}';
    final surge = o.tier == ReassignmentOfferTierEnum.surge;
    return _Banner(
      icon: surge ? Icons.priority_high_rounded : Icons.swap_horiz_rounded,
      title: '${surge ? 'Priority ride' : 'Backup request'}: pickup at ${o.pickupTime}',
      body: 'A driver has not started their route. Take over $riders, about ${o.distanceKm.toStringAsFixed(1)} km '
          'from your start? First to accept gets it.',
      actions: [
        AppButton(
            label: 'Accept',
            icon: Icons.check_rounded,
            loading: _busy == 'accept',
            onPressed: _busy == null ? () => _answer(true) : null),
        const SizedBox(height: Tokens.spaceSm),
        AppButton(
            label: 'Not this time',
            variant: AppButtonVariant.secondary,
            loading: _busy == 'decline',
            onPressed: _busy == null ? () => _answer(false) : null),
      ],
    );
  }
}
