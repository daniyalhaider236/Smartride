import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../commute/data/commute_repository.dart';

const _open = {RideStatus.scheduled, RideStatus.confirmed, RideStatus.skipped};

String rideStatusText(RideStatus s) => switch (s) {
      RideStatus.scheduled => 'Going unless you skip',
      RideStatus.confirmed => 'Going',
      RideStatus.skipped => 'Skipped',
      RideStatus.assigned => 'Driver assigned',
      RideStatus.unassigned => 'No driver found',
      RideStatus.inProgress => 'On the way',
      RideStatus.completed => 'Completed',
      RideStatus.cancelled => 'Cancelled',
      _ => s.name,
    };

DateTime dateOf(Date d) => DateTime(d.year, d.month, d.day);

String dayName(DateTime day, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  return names[day.weekday - 1];
}

/// One decision per day: travel or skip. Applies to every leg of that day that is still open (Task-4.12).
class DayChoiceCard extends ConsumerStatefulWidget {
  const DayChoiceCard({super.key, required this.day, required this.rides, this.now});
  final DateTime day;
  final List<RideInstance> rides;

  /// Clock for tests; defaults to the device clock.
  final DateTime Function()? now;

  @override
  ConsumerState<DayChoiceCard> createState() => _DayChoiceCardState();
}

class _DayChoiceCardState extends ConsumerState<DayChoiceCard> {
  bool _busy = false;

  DateTime get _now => (widget.now ?? DateTime.now)();

  Future<void> _choose(bool travel) async {
    setState(() => _busy = true);
    final repo = ref.read(commuteRepositoryProvider);
    try {
      for (final r in widget.rides.where((r) => _open.contains(r.status))) {
        await repo.choose(r.id, travel: travel);
      }
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      ref.invalidate(ridesProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final rides = widget.rides;
    final deadline = rides.first.confirmDeadline.toLocal();
    final locked = !_now.isBefore(deadline);
    final skipped = rides.every((r) => r.status == RideStatus.skipped);
    final allOpen = rides.every((r) => _open.contains(r.status));
    final legs = rides.map((r) => '${r.leg == Leg.outbound ? 'Pickup' : 'Return'} ${r.pickupTime}').join(' · ');
    final status = skipped ? 'Skipped' : rideStatusText(locked && rides.first.status == RideStatus.scheduled
        ? RideStatus.confirmed
        : rides.first.status);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(dayName(widget.day, _now), style: t.titleMedium)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd, vertical: Tokens.spaceXs),
                decoration: BoxDecoration(
                  color: skipped ? c.warningSurface : c.successSurface,
                  borderRadius: BorderRadius.circular(Tokens.radiusPill),
                ),
                child: Text(status, style: t.labelSmall!.copyWith(color: skipped ? c.warningText : c.successText)),
              ),
            ],
          ),
          const SizedBox(height: Tokens.spaceXs),
          Text(legs, style: t.bodyMedium!.copyWith(color: c.textMuted)),
          const SizedBox(height: Tokens.spaceMd),
          if (locked || !allOpen)
            Text(rides.any((r) => r.status == RideStatus.assigned)
                    ? 'Your driver is set for this day.'
                    : locked ? 'Choices closed at 10:00 PM the night before.' : 'Your ride for this day is being arranged.',
                style: t.bodySmall)
          else ...[
            Text('You can change this until ${TimeOfDay.fromDateTime(deadline).format(context)} '
                '${_whenWord(dayName(DateTime(deadline.year, deadline.month, deadline.day), _now))}. '
                'If you do nothing, you are going.', style: t.bodySmall),
            const SizedBox(height: Tokens.spaceLg),
            skipped
                ? AppButton(label: 'I\'ll travel after all', loading: _busy, onPressed: _busy ? null : () => _choose(true))
                : Row(children: [
                    Expanded(
                      child: AppButton(label: 'Skip', variant: AppButtonVariant.secondary, loading: _busy,
                          onPressed: _busy ? null : () => _choose(false)),
                    ),
                    const SizedBox(width: Tokens.spaceMd),
                    Expanded(
                      child: AppButton(
                          label: rides.every((r) => r.status == RideStatus.confirmed) ? 'Confirmed' : 'I\'m going',
                          icon: Icons.check,
                          onPressed: _busy || rides.every((r) => r.status == RideStatus.confirmed)
                              ? null
                              : () => _choose(true)),
                    ),
                  ]),
          ],
        ],
      ),
    );
  }
}

String _whenWord(String day) => switch (day) {
      'Today' => 'tonight',
      'Tomorrow' => 'tomorrow',
      _ => 'on $day',
    };

/// Groups rides by service date, earliest first.
Map<DateTime, List<RideInstance>> ridesByDay(Iterable<RideInstance> rides) {
  final out = <DateTime, List<RideInstance>>{};
  for (final r in rides) {
    out.putIfAbsent(dateOf(r.serviceDate), () => []).add(r);
  }
  return Map.fromEntries(out.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
}
