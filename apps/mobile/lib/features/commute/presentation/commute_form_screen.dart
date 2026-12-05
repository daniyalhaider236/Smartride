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

/// Rider's weekly commute: where from, where to, which days, what times (Task-4.4).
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
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _pickup = placeOf(e.pickup);
      _dropoff = placeOf(e.dropoff);
      _days = e.weekdays.map((d) => d.name).toSet();
      _outbound = parseHhmm(e.outboundTime);
      _return = parseHhmm(e.returnTime);
    }
  }

  String? _check() {
    if (_pickup == null || _dropoff == null) return 'Choose both your pickup and drop-off points.';
    if (_days.isEmpty) return 'Choose at least one day.';
    if (_outbound == null) return 'Choose the time you leave.';
    if (_return != null && minutes(_return!) <= minutes(_outbound!)) {
      return 'The return time must be later than the morning time.';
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
    final start = widget.existing?.startDate.toDateTime() ?? DateTime.now();
    try {
      await ref.read(commuteRepositoryProvider).save(
            CommuteDraft(pickup: _pickup!, dropoff: _dropoff!, weekdays: _days, outboundTime: hhmm(_outbound!),
                returnTime: _return == null ? null : hhmm(_return!), startDate: start),
            id: widget.existing?.id,
          );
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
    );
  }
}
