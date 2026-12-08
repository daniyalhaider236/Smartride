import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// Weekday keys in contract order (bit 0 = Monday).
const weekdayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const _weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String weekdaySummary(Iterable<String> days) {
  final set = days.toSet();
  if (set.length == 7) return 'Every day';
  if (set.length == 5 && !set.contains('sat') && !set.contains('sun')) return 'Mon to Fri';
  return [
    for (var i = 0; i < 7; i++)
      if (set.contains(weekdayKeys[i])) _weekdayShort[i],
  ].join(', ');
}

/// Seven toggle chips, Monday first.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({super.key, required this.selected, required this.onChanged});
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Tokens.spaceSm,
      runSpacing: Tokens.spaceSm,
      children: [
        for (var i = 0; i < 7; i++)
          FilterChip(
            label: Text(_weekdayShort[i]),
            selected: selected.contains(weekdayKeys[i]),
            showCheckmark: false,
            onSelected: (on) {
              final next = {...selected};
              on ? next.add(weekdayKeys[i]) : next.remove(weekdayKeys[i]);
              onChanged(next);
            },
          ),
      ],
    );
  }
}

String hhmm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay? parseHhmm(String? s) {
  if (s == null) return null;
  final p = s.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}

int minutes(TimeOfDay t) => t.hour * 60 + t.minute;

/// A tappable row showing a clock time; null shows the placeholder.
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Choose time',
    this.onClear,
  });
  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;
  final String placeholder;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label, ${value == null ? placeholder : value!.format(context)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.radiusInner),
        onTap: () async {
          final picked = await showTimePicker(
            context: context,
            initialTime: value ?? const TimeOfDay(hour: 8, minute: 0),
          );
          if (picked != null) onChanged(picked);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: Tokens.sizeTouchMin),
          padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceLg, vertical: Tokens.spaceMd),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(Tokens.radiusInner),
            border: Border.all(color: c.border, width: Tokens.borderControl),
          ),
          child: Row(
            children: [
              Icon(Icons.schedule, color: c.textMuted, size: Tokens.sizeIcon),
              const SizedBox(width: Tokens.spaceMd),
              Expanded(child: Text(label, style: t.bodySmall)),
              Text(
                value == null ? placeholder : value!.format(context),
                style: t.labelLarge!.copyWith(color: value == null ? c.textMuted : c.text),
              ),
              if (value != null && onClear != null)
                IconButton(onPressed: onClear, icon: const Icon(Icons.close), tooltip: 'Remove $label'),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tappable row showing a chosen place, or a prompt to choose one.
class PlaceField extends StatelessWidget {
  const PlaceField({super.key, required this.label, required this.value, required this.onTap, required this.icon});
  final String label;
  final String? value;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$label, ${value ?? 'not set'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.radiusInner),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: Tokens.sizeTouchMin + Tokens.spaceLg),
          padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceLg, vertical: Tokens.spaceMd),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(Tokens.radiusInner),
            border: Border.all(color: c.border, width: Tokens.borderControl),
          ),
          child: Row(
            children: [
              Icon(icon, color: c.primary, size: Tokens.sizeIcon),
              const SizedBox(width: Tokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: t.bodySmall),
                    Text(
                      value ?? 'Choose on map',
                      style: t.labelLarge!.copyWith(color: value == null ? c.textMuted : c.text),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Per-day schedules (Task-3.12) ---

const weekdayLong = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String weekdayShort(String key) => _weekdayShort[weekdayKeys.indexOf(key)];

/// Card text for a weekly schedule given as (day, times text) pairs in weekday order: a days line and one times
/// line when every day has the same times, otherwise a line per day.
(String, List<String>) scheduleSummary(List<(String, String)> days) {
  final texts = days.map((d) => d.$2).toSet();
  if (texts.length <= 1) return (weekdaySummary(days.map((d) => d.$1)), texts.toList());
  return ('Different times each day', [for (final d in days) '${weekdayShort(d.$1)}  ${d.$2}']);
}

/// One clock time on a day's row. [pairedWith] is the slot cleared together with this one (a window's other end).
class TimeSlot {
  const TimeSlot(this.label, {this.optional = false, this.placeholder = 'Choose time', this.pairedWith});
  final String label;
  final bool optional;
  final String placeholder;
  final int? pairedWith;
}

/// "Same every day" or "Different each day".
class ScheduleModeSwitch extends StatelessWidget {
  const ScheduleModeSwitch({super.key, required this.perDay, required this.onChanged});
  final bool perDay;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: false, label: Text('Same every day')),
        ButtonSegment(value: true, label: Text('Different each day')),
      ],
      selected: {perDay},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

/// Each weekday on its own row: off, or on with its own times. [days] holds the days that are on, keyed by
/// weekday key; a day switched on starts from [defaults].
class PerDayScheduleEditor extends StatelessWidget {
  const PerDayScheduleEditor({
    super.key,
    required this.days,
    required this.slots,
    required this.defaults,
    required this.onChanged,
  });
  final Map<String, List<TimeOfDay?>> days;
  final List<TimeSlot> slots;
  final List<TimeOfDay?> defaults;
  final ValueChanged<Map<String, List<TimeOfDay?>>> onChanged;

  void _set(String day, List<TimeOfDay?>? times) {
    final next = {...days};
    times == null ? next.remove(day) : next[day] = times;
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 7; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.spaceSm),
            // Material (not a coloured box) so the switch row's ink shows on the card.
            child: Material(
              color: c.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Tokens.radiusInner),
                side: BorderSide(color: c.border, width: Tokens.borderControl),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(weekdayLong[i], style: t.labelLarge),
                      subtitle: days.containsKey(weekdayKeys[i])
                          ? null
                          : Text('Off', style: t.bodySmall!.copyWith(color: c.textMuted)),
                      value: days.containsKey(weekdayKeys[i]),
                      onChanged: (on) => _set(weekdayKeys[i], on ? [...defaults] : null),
                    ),
                    if (days[weekdayKeys[i]] case final times?)
                      for (var j = 0; j < slots.length; j++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Tokens.spaceSm),
                          child: TimeField(
                            label: '${weekdayShort(weekdayKeys[i])} ${slots[j].label.toLowerCase()}',
                            value: times[j],
                            placeholder: slots[j].placeholder,
                            onChanged: (v) => _set(weekdayKeys[i], [...times]..[j] = v),
                            onClear: slots[j].optional
                                ? () {
                                    final next = [...times]..[j] = null;
                                    if (slots[j].pairedWith case final k?) next[k] = null;
                                    _set(weekdayKeys[i], next);
                                  }
                                : null,
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
