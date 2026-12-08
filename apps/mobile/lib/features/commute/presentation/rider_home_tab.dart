import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/schedule_fields.dart';
import '../../../core/widgets/vehicle_art.dart';
import '../data/commute_repository.dart';
import 'commute_form_screen.dart';

/// Rider home: the weekly commute, or a prompt to set one up.
class RiderHomeTab extends ConsumerWidget {
  const RiderHomeTab({super.key, required this.firstName, this.below = const []});
  final String firstName;

  /// Extra cards shown under the commute (tomorrow's ride, Task-4.12).
  final List<Widget> below;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commute = ref.watch(activeCommuteProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(activeCommuteProvider);
        ref.invalidate(ridesProvider);
        await ref.read(activeCommuteProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceSm, Tokens.spaceXl, Tokens.spaceXxl),
        children: [
          HeroBanner(
            eyebrow: 'RIDER',
            title: 'Hello, $firstName',
            subtitle: 'Same route, shared seats, every weekday.',
            passengers: 2,
          ),
          const SizedBox(height: Tokens.spaceXxl),
          commute.when(
            loading: () => const Center(child: Padding(
                padding: EdgeInsets.all(Tokens.spaceXxl), child: CircularProgressIndicator())),
            error: (e, _) => ErrorCard(
                message: ApiFailure.from(e).message, onRetry: () => ref.invalidate(activeCommuteProvider)),
            data: (c) => c == null ? const _SetUpCard() : CommuteCard(commute: c),
          ),
          if (commute.valueOrNull != null) ...below,
        ],
      ),
    );
  }
}

class _SetUpCard extends StatelessWidget {
  const _SetUpCard();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Set up your weekly commute', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          Text('Tell us where you start, where you go and when. We find a driver going your way every day.',
              style: t.bodySmall),
          const SizedBox(height: Tokens.spaceLg),
          AppButton(label: 'Set up commute', icon: Icons.add_location_alt,
              onPressed: () => CommuteFormScreen.open(context)),
        ],
      ),
    );
  }
}

/// Summary of the active commute with edit and cancel.
class CommuteCard extends ConsumerStatefulWidget {
  const CommuteCard({super.key, required this.commute});
  final Commute commute;

  @override
  ConsumerState<CommuteCard> createState() => _CommuteCardState();
}

class _CommuteCardState extends ConsumerState<CommuteCard> {
  bool _busy = false;

  Future<void> _cancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Stop this commute?'),
        content: const Text('Rides not yet locked are cancelled. Tonight\'s locked ride stays as it is.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Stop commute')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(commuteRepositoryProvider).cancel(widget.commute.id);
      ref.invalidate(activeCommuteProvider);
      ref.invalidate(ridesProvider);
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final m = widget.commute;
    final (days, timeLines) = scheduleSummary([
      for (final d in commuteDays(m)) (d.$1, d.$3 == null ? 'Pickup ${d.$2}' : 'Pickup ${d.$2} · return ${d.$3}')
    ]);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your commute', style: t.bodySmall),
          const SizedBox(height: Tokens.spaceSm),
          _Stop(icon: Icons.trip_origin, label: m.pickup.label ?? 'Pickup', color: c.primary),
          // Dotted link between the two stops, under the centre of the stop icons.
          Padding(
            padding: const EdgeInsets.only(left: Tokens.sizeIcon / 2 - 1),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 2,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 1.5),
                    color: c.primary.withValues(alpha: 0.45),
                  ),
              ]),
            ),
          ),
          _Stop(icon: Icons.place, label: m.dropoff.label ?? 'Drop-off', color: c.primary),
          const SizedBox(height: Tokens.spaceLg),
          Text(days, style: t.labelLarge),
          const SizedBox(height: Tokens.spaceXs),
          for (final line in timeLines) Text(line, style: t.bodyMedium!.copyWith(color: c.textMuted)),
          const SizedBox(height: Tokens.spaceLg),
          Row(
            children: [
              Expanded(
                child: AppButton(label: 'Change', variant: AppButtonVariant.secondary,
                    height: Tokens.sizeButtonSecondary, onPressed: _busy ? null : () => CommuteFormScreen.open(context, existing: m)),
              ),
              const SizedBox(width: Tokens.spaceMd),
              Expanded(
                child: AppButton(label: 'Stop', variant: AppButtonVariant.secondary, loading: _busy,
                    height: Tokens.sizeButtonSecondary, onPressed: _busy ? null : _cancel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: Tokens.sizeIcon, color: color),
        const SizedBox(width: Tokens.spaceMd),
        Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
      ]);
}

/// Inline error with a retry action.
class ErrorCard extends StatelessWidget {
  const ErrorCard({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: c.warningText)),
          const SizedBox(height: Tokens.spaceMd),
          AppButton(label: 'Try again', variant: AppButtonVariant.secondary, height: Tokens.sizeButtonSecondary,
              onPressed: onRetry),
        ],
      ),
    );
  }
}
