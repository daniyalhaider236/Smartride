import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/location_picker.dart';
import '../../../core/widgets/schedule_fields.dart';
import '../data/commute_repository.dart';

/// Rider's weekly commute: where from, where to, which days, what times (Task-4.4); each day can have its own
/// times or be off (Task-3.12).
class CommuteFormScreen extends ConsumerStatefulWidget {
  const CommuteFormScreen({super.key, this.existing});
  final Commute? existing;

  static Future<bool?> open(BuildContext context, {Commute? existing}) {
    final theme = Theme.of(context);
    return Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => Theme(data: theme, child: CommuteFormScreen(existing: existing))));
  }

  @override
  ConsumerState<CommuteFormScreen> createState() => _CommuteFormScreenState();
}

class _CommuteFormScreenState extends ConsumerState<CommuteFormScreen> {
  PickedPlace? _pickup;
  PickedPlace? _dropoff;
  Set<String> _days = {'mon', 'tue', 'wed', 'thu', 'fri'};
  TimeOfDay? _outbound = const TimeOfDay(hour: 7, minute: 30);
  TimeOfDay? _return = const TimeOfDay(hour: 17, minute: 0);
  bool _perDay = false;
  Map<String, List<TimeOfDay?>> _perDayTimes = {};
  bool _busy = false;

  static const _slots = [
    TimeSlot('Pickup'),
    TimeSlot('Return pickup', optional: true, placeholder: 'No return ride'),
  ];
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _pickup = placeOf(e.pickup);
      _dropoff = placeOf(e.dropoff);
      final days = commuteDays(e);
      _days = days.map((d) => d.$1).toSet();
      if (days.isNotEmpty) {
        _outbound = parseHhmm(days.first.$2);
        _return = parseHhmm(days.first.$3);
      }
      _perDay = hasPerDayTimes(e);
      _perDayTimes = {for (final d in days) d.$1: [parseHhmm(d.$2), parseHhmm(d.$3)]};
    }
  }

  void _setMode(bool perDay) => setState(() {
        if (perDay && _perDayTimes.isEmpty) {
          _perDayTimes = {for (final d in _days) d: [_outbound, _return]};
        } else if (!perDay && _perDayTimes.isNotEmpty) {
          _days = _perDayTimes.keys.toSet();
        }
        _perDay = perDay;
      });

  static String? _checkTimes(TimeOfDay? out, TimeOfDay? ret, String prefix) {
    if (out == null) return '${prefix}Choose the time you leave.';
    if (ret != null && minutes(ret) <= minutes(out)) return '${prefix}The return time must be later than the pickup.';
    return null;
  }

  String? _check() {
    if (_pickup == null || _dropoff == null) return 'Choose both your pickup and drop-off points.';
    if (_perDay) {
      if (_perDayTimes.isEmpty) return 'Turn on at least one day.';
      for (final k in weekdayKeys) {
        final v = _perDayTimes[k];
        if (v == null) continue;
        final p = _checkTimes(v[0], v[1], '${weekdayLong[weekdayKeys.indexOf(k)]}: ');
        if (p != null) return p;
      }
      return null;
    }
    if (_days.isEmpty) return 'Choose at least one day.';
    return _checkTimes(_outbound, _return, '');
  }

  CommuteDraft _draft(DateTime start) => _perDay
      ? CommuteDraft(pickup: _pickup!, dropoff: _dropoff!, startDate: start, schedule: {
          for (final k in weekdayKeys)
            if (_perDayTimes[k] case final v?) k: (hhmm(v[0]!), v[1] == null ? null : hhmm(v[1]!))
        })
      : CommuteDraft(pickup: _pickup!, dropoff: _dropoff!, weekdays: _days, outboundTime: hhmm(_outbound!),
          returnTime: _return == null ? null : hhmm(_return!), startDate: start);

  Future<void> _save() async {
    final problem = _check();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final start = widget.existing?.startDate.toDateTime() ?? DateTime.now();
    try {
      await ref.read(commuteRepositoryProvider).save(_draft(start), id: widget.existing?.id);
      ref.invalidate(activeCommuteProvider);
      ref.invalidate(ridesProvider);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (f) {
      setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return FormPage(
      title: widget.existing == null ? 'Your weekly commute' : 'Change your commute',
      subtitle: 'We match you with a driver going the same way. Each evening you can skip the next day.',
      error: _error,
      action: AppButton(label: 'Save commute', loading: _busy, onPressed: _save),
      children: [
        PlaceField(
          label: 'Pickup',
          value: _pickup?.label,
          icon: Icons.trip_origin,
          onTap: () async {
            final p = await LocationPickerScreen.open(context,
                title: 'Pickup point', initial: _pickup, defaultLabel: 'Home');
            if (p != null) setState(() => _pickup = p);
          },
        ),
        const SizedBox(height: Tokens.spaceMd),
        PlaceField(
          label: 'Drop-off',
          value: _dropoff?.label,
          icon: Icons.place,
          onTap: () async {
            final p = await LocationPickerScreen.open(context,
                title: 'Drop-off point', initial: _dropoff ?? _pickup, defaultLabel: 'University');
            if (p != null) setState(() => _dropoff = p);
          },
        ),
        const SizedBox(height: Tokens.spaceXl),
        Text('Schedule', style: t.titleMedium),
        const SizedBox(height: Tokens.spaceSm),
        ScheduleModeSwitch(perDay: _perDay, onChanged: _setMode),
        const SizedBox(height: Tokens.spaceLg),
        if (_perDay)
          PerDayScheduleEditor(
            days: _perDayTimes,
            slots: _slots,
            defaults: [_outbound, _return],
            onChanged: (d) => setState(() => _perDayTimes = d),
          )
        else ...[
          Text('Days', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          WeekdayPicker(selected: _days, onChanged: (d) => setState(() => _days = d)),
          const SizedBox(height: Tokens.spaceXl),
          Text('Times', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          TimeField(label: 'Pickup in the morning', value: _outbound, onChanged: (v) => setState(() => _outbound = v)),
          const SizedBox(height: Tokens.spaceMd),
          TimeField(
            label: 'Return pickup',
            value: _return,
            placeholder: 'No return ride',
            onChanged: (v) => setState(() => _return = v),
            onClear: () => setState(() => _return = null),
          ),
        ],
      ],
    );
  }
}
