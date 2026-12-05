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

/// Driver's weekly route, days, time windows and seats (Task-4.11).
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
  bool _busy = false;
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
      _outStart = parseHhmm(d.outbound.$1);
      _outEnd = parseHhmm(d.outbound.$2);
      _retStart = parseHhmm(d.ret?.$1);
      _retEnd = parseHhmm(d.ret?.$2);
      _seats = d.seats;
    }
  }

  String? _check() {
    if (_origin == null || _destination == null) return 'Choose where you start and where you go.';
    if (_days.isEmpty) return 'Choose at least one day.';
    if (_outStart == null || _outEnd == null || minutes(_outStart!) >= minutes(_outEnd!)) {
      return 'The morning window must start before it ends.';
    }
    if ((_retStart == null) != (_retEnd == null)) return 'Set both ends of the return window, or neither.';
    if (_retStart != null) {
      if (minutes(_retStart!) >= minutes(_retEnd!)) return 'The return window must start before it ends.';
      if (minutes(_retStart!) < minutes(_outEnd!)) return 'The return window must start after the morning window.';
    }
    return null;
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
            outbound: (hhmm(_outStart!), hhmm(_outEnd!)),
            ret: _retStart == null ? null : (hhmm(_retStart!), hhmm(_retEnd!)),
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
