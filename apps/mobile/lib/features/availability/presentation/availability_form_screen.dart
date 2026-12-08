import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/location_picker.dart';
import '../../../core/widgets/schedule_fields.dart';
import '../data/availability_repository.dart';

/// Driver's weekly route, days, time windows and seats (Task-4.11); each day can have its own windows or be off
/// (Task-3.12).
class AvailabilityFormScreen extends ConsumerStatefulWidget {
  const AvailabilityFormScreen({super.key, this.existing});
  final Availability? existing;

  static Future<bool?> open(BuildContext context, {Availability? existing}) {
    final theme = Theme.of(context);
    return Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => Theme(data: theme, child: AvailabilityFormScreen(existing: existing))));
  }

  @override
  ConsumerState<AvailabilityFormScreen> createState() => _AvailabilityFormScreenState();
}

class _AvailabilityFormScreenState extends ConsumerState<AvailabilityFormScreen> {
  PickedPlace? _origin;
  PickedPlace? _destination;
  Set<String> _days = {'mon', 'tue', 'wed', 'thu', 'fri'};
  TimeOfDay? _outStart = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay? _outEnd = const TimeOfDay(hour: 8, minute: 30);
  TimeOfDay? _retStart = const TimeOfDay(hour: 16, minute: 0);
  TimeOfDay? _retEnd = const TimeOfDay(hour: 17, minute: 30);
  int _seats = 3;
  bool _perDay = false;
  Map<String, List<TimeOfDay?>> _perDayTimes = {};
  bool _busy = false;

  static const _slots = [
    TimeSlot('Leave earliest'),
    TimeSlot('Leave latest'),
    TimeSlot('Return earliest', optional: true, placeholder: 'No return', pairedWith: 3),
    TimeSlot('Return latest', optional: true, placeholder: 'No return', pairedWith: 2),
  ];
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      final d = AvailabilityDraft.of(e);
      _origin = d.origin;
      _destination = d.destination;
      _days = d.weekdays;
      _outStart = parseHhmm(d.outbound?.$1);
      _outEnd = parseHhmm(d.outbound?.$2);
      _retStart = parseHhmm(d.ret?.$1);
      _retEnd = parseHhmm(d.ret?.$2);
      _seats = d.seats;
      _perDay = d.schedule != null;
      _perDayTimes = {
        for (final x in availabilityDays(e))
          x.$1: [
            parseHhmm(x.$2.$1.$1), parseHhmm(x.$2.$1.$2), parseHhmm(x.$2.$2?.$1), parseHhmm(x.$2.$2?.$2)
          ]
      };
    }
  }

  void _setMode(bool perDay) => setState(() {
        if (perDay && _perDayTimes.isEmpty) {
          _perDayTimes = {for (final d in _days) d: [_outStart, _outEnd, _retStart, _retEnd]};
        } else if (!perDay && _perDayTimes.isNotEmpty) {
          _days = _perDayTimes.keys.toSet();
        }
        _perDay = perDay;
      });

  static String? _checkWindows(List<TimeOfDay?> w, String prefix) {
    final [os, oe, rs, re] = w;
    if (os == null || oe == null || minutes(os) >= minutes(oe)) {
      return '${prefix}The morning window must start before it ends.';
    }
    if ((rs == null) != (re == null)) return '${prefix}Set both ends of the return window, or neither.';
    if (rs != null && re != null) {
      if (minutes(rs) >= minutes(re)) return '${prefix}The return window must start before it ends.';
      if (minutes(rs) < minutes(oe)) return '${prefix}The return window must start after the morning window.';
    }
    return null;
  }

  static (String, String)? _pair(TimeOfDay? a, TimeOfDay? b) => a == null || b == null ? null : (hhmm(a), hhmm(b));

  String? _check() {
    if (_origin == null || _destination == null) return 'Choose where you start and where you go.';
    if (_perDay) {
      if (_perDayTimes.isEmpty) return 'Turn on at least one day.';
      for (final k in weekdayKeys) {
        final v = _perDayTimes[k];
        if (v == null) continue;
        final p = _checkWindows(v, '${weekdayLong[weekdayKeys.indexOf(k)]}: ');
        if (p != null) return p;
      }
      return null;
    }
    if (_days.isEmpty) return 'Choose at least one day.';
    return _checkWindows([_outStart, _outEnd, _retStart, _retEnd], '');
  }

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
    try {
      await ref.read(availabilityRepositoryProvider).save(AvailabilityDraft(
            origin: _origin!,
            destination: _destination!,
            weekdays: _days,
            outbound: _pair(_outStart, _outEnd),
            ret: _pair(_retStart, _retEnd),
            schedule: !_perDay
                ? null
                : {
                    for (final k in weekdayKeys)
                      if (_perDayTimes[k] case final v?) k: (_pair(v[0], v[1])!, _pair(v[2], v[3]))
                  },
            seats: _seats,
            isActive: widget.existing?.isActive ?? true,
          ));
      ref.invalidate(availabilityProvider);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (f) {
      setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _gap() => const SizedBox(height: Tokens.spaceMd);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return FormPage(
      title: widget.existing == null ? 'Your route' : 'Change your route',
      subtitle: 'Riders whose pickup and drop-off lie along your way are matched to you each night at 10:15 PM.',
      error: _error,
      action: AppButton(label: 'Save route', loading: _busy, height: Tokens.sizeButtonDriverPrimary, onPressed: _save),
      children: [
        PlaceField(
          label: 'Start',
          value: _origin?.label,
          icon: Icons.trip_origin,
          onTap: () async {
            final p = await LocationPickerScreen.open(context, title: 'Where you start', initial: _origin,
                defaultLabel: 'Home');
            if (p != null) setState(() => _origin = p);
          },
        ),
        _gap(),
        PlaceField(
          label: 'Destination',
          value: _destination?.label,
          icon: Icons.place,
          onTap: () async {
            final p = await LocationPickerScreen.open(context, title: 'Where you go',
                initial: _destination ?? _origin, defaultLabel: 'Office');
            if (p != null) setState(() => _destination = p);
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
            defaults: [_outStart, _outEnd, _retStart, _retEnd],
            onChanged: (d) => setState(() => _perDayTimes = d),
          )
        else ...[
          Text('Days', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          WeekdayPicker(selected: _days, onChanged: (d) => setState(() => _days = d)),
          const SizedBox(height: Tokens.spaceXl),
          Text('Morning departure window', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          TimeField(label: 'Earliest', value: _outStart, onChanged: (v) => setState(() => _outStart = v)),
          _gap(),
          TimeField(label: 'Latest', value: _outEnd, onChanged: (v) => setState(() => _outEnd = v)),
          const SizedBox(height: Tokens.spaceXl),
          Text('Return window', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          TimeField(label: 'Earliest', value: _retStart, placeholder: 'No return',
              onChanged: (v) => setState(() => _retStart = v),
              onClear: () => setState(() => _retStart = _retEnd = null)),
          _gap(),
          TimeField(label: 'Latest', value: _retEnd, placeholder: 'No return',
              onChanged: (v) => setState(() => _retEnd = v),
              onClear: () => setState(() => _retStart = _retEnd = null)),
        ],
        const SizedBox(height: Tokens.spaceXl),
        Text('Seats you offer', style: t.titleMedium),
        const SizedBox(height: Tokens.spaceSm),
        SegmentedButton<int>(
          segments: [for (var i = 1; i <= 4; i++) ButtonSegment(value: i, label: Text('$i'))],
          selected: {_seats},
          onSelectionChanged: (s) => setState(() => _seats = s.first),
        ),
      ],
    );
  }
}
