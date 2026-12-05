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
  return [for (var i = 0; i < 7; i++) if (set.contains(weekdayKeys[i])) _weekdayShort[i]].join(', ');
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
  const TimeField({super.key, required this.label, required this.value, required this.onChanged,
      this.placeholder = 'Choose time', this.onClear});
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
          final picked = await showTimePicker(context: context, initialTime: value ?? const TimeOfDay(hour: 8, minute: 0));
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
              Text(value == null ? placeholder : value!.format(context),
                  style: t.labelLarge!.copyWith(color: value == null ? c.textMuted : c.text)),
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
                    Text(value ?? 'Choose on map', style: t.labelLarge!.copyWith(color: value == null ? c.textMuted : c.text)),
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
